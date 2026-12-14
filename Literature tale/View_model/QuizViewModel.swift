import FoundationModels
import SwiftUI

// ViewModel do quiz da lousa (MVVM): guarda as perguntas, a resposta escolhida e os acertos.
// A tela (Quiz_view) só mostra o que está aqui e avisa quando a criança toca numa opção.
//
// Mesmo padrão "liso" do Narrator:
//  - começa a gerar cedo (prepare), uma vez só;
//  - um "vigia" de 15 s cancela a IA se ela demorar;
//  - se a IA falhar ou não existir no aparelho, usa o quiz fixo do Livro.
@Observable
final class QuizViewModel {
    var questions: [QuizQuestion] = []
    var currentIndex = 0
    var selectedIndex: Int? = nil
    var score = 0
    var isLoading = true

    private let timeout: Duration = .seconds(15)
    private let temperature = 0.4
    private var generation: Task<Void, Never>?

    var currentQuestion: QuizQuestion? {
        questions.indices.contains(currentIndex) ? questions[currentIndex] : nil
    }
    var hasAnswered: Bool { selectedIndex != nil }
    var isLastQuestion: Bool { currentIndex >= questions.count - 1 }
    var answeredCorrectly: Bool { selectedIndex == currentQuestion?.correctIndex }

    func prepare(_ livro: Livro) {
        guard generation == nil else { return }
        isLoading = true

        generation = Task {
            let generated = await generate(livro)
            finish(generated, livro: livro)
        }

        // Vigia: passou do tempo e ainda carregando? Cancela e usa o quiz fixo.
        Task {
            try? await Task.sleep(for: timeout)
            if isLoading {
                print("Quiz: a IA demorou demais, usando o quiz fixo.")
                generation?.cancel()
            }
        }
    }

    // A criança tocou numa opção
    func choose(_ index: Int) {
        guard !hasAnswered, let question = currentQuestion else { return }
        selectedIndex = index
        if index == question.correctIndex {
            score += 1
        }
    }

    // Próxima pergunta
    func next() {
        guard !isLastQuestion else { return }
        currentIndex += 1
        selectedIndex = nil
    }

    private func generate(_ livro: Livro) async -> [QuizQuestion]? {
        guard Authentication.estaDisponivel, #available(iOS 26, *) else { return nil }

        do {
            let modelo = SystemLanguageModel(guardrails: .permissiveContentTransformations)
            let sessao = LanguageModelSession(model: modelo, instructions: Instructions.quizBehavior)
            let opcoes = GenerationOptions(temperature: temperature)

            // Com `generating:`, a resposta já vem no formato GeneratedQuiz (@Generable)
            let resposta = try await sessao.respond(to: Instructions.quizPrompt(about: livro),
                                                    generating: GeneratedQuiz.self,
                                                    options: opcoes)
            // Só ficam as perguntas cuja resposta certa está nos fatos do livro
            let perguntas = resposta.content.questions.compactMap { $0.asQuizQuestion(checkingWith: livro) }
            return perguntas.isEmpty ? nil : perguntas
        } catch {
            // Inclui o cancelamento do vigia
            print("Quiz: erro ao gerar o quiz: \(error)")
            return nil
        }
    }

    private func finish(_ generated: [QuizQuestion]?, livro: Livro) {
        // Se a IA acertou menos de 3, completa com perguntas do quiz fixo
        var base = generated ?? []
        for fixa in livro.fallbackQuiz where base.count < livro.fallbackQuiz.count {
            // Não repete uma pergunta que a IA já fez (mesma resposta certa)
            let repetida = base.contains {
                QuizCheck.normalized($0.correctAnswer) == QuizCheck.normalized(fixa.correctAnswer)
            }
            if !repetida {
                base.append(fixa)
            }
        }
        if base.count > livro.fallbackQuiz.count {
            base = Array(base.prefix(livro.fallbackQuiz.count))
        }
        // Embaralha as opções para a certa não ficar sempre no mesmo lugar
        questions = base.map { $0.shuffled() }
        currentIndex = 0
        selectedIndex = nil
        score = 0
        isLoading = false
    }
}
