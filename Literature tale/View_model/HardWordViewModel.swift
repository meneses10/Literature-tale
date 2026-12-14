import FoundationModels
import SwiftUI

// ViewModel das palavras difíceis da lousa.
// A criança toca numa palavra e aparece uma explicação curta.
// Cada palavra é explicada uma vez só: depois fica guardada (cache).
// Mesmo padrão do Narrator: vigia de 15 s e significado fixo se a IA falhar.
@Observable
final class HardWordViewModel {
    var selected: HardWord? = nil
    var meaning = ""
    var finished = false

    private let timeout: Duration = .seconds(15)
    private let maxTokens = 80
    private let temperature = 0.4
    private var generation: Task<Void, Never>?
    private var cache: [String: String] = [:]

    func explain(_ word: HardWord, in livro: Livro) {
        // Tocou de novo na palavra que já está sendo explicada: nada a fazer
        if selected == word && !finished { return }
        // Tocou outra palavra no meio: para a explicação anterior
        generation?.cancel()
        selected = word

        if let pronto = cache[word.word] {
            meaning = pronto
            finished = true
            return
        }

        meaning = ""
        finished = false

        let tarefa = Task {
            await generate(word, livro: livro)
            // Se a criança já tocou outra palavra, não mexe na tela
            guard selected == word else { return }
            finish(word)
        }
        generation = tarefa

        Task {
            try? await Task.sleep(for: timeout)
            if selected == word && meaning.isEmpty && !finished {
                print("HardWord: a IA demorou demais, usando o significado fixo.")
                tarefa.cancel()
            }
        }
    }

    func close() {
        generation?.cancel()
        selected = nil
    }

    private func generate(_ word: HardWord, livro: Livro) async {
        guard Authentication.estaDisponivel, #available(iOS 26, *) else { return }

        do {
            let modelo = SystemLanguageModel(guardrails: .permissiveContentTransformations)
            let sessao = LanguageModelSession(model: modelo, instructions: Instructions.wordBehavior)
            let opcoes = GenerationOptions(temperature: temperature, maximumResponseTokens: maxTokens)
            let fluxo = sessao.streamResponse(to: Instructions.wordPrompt(word, in: livro), options: opcoes)

            for try await parcial in fluxo {
                guard selected == word else { return }
                meaning = parcial.content
            }
        } catch {
            print("HardWord: erro ao explicar \"\(word.word)\": \(error)")
            if selected == word { meaning = "" }
        }
    }

    private func finish(_ word: HardWord) {
        if meaning.isEmpty {
            meaning = word.fallbackMeaning
        }
        cache[word.word] = meaning
        finished = true
    }
}
