import Foundation
import FoundationModels

// Uma pergunta do quiz da lousa. É o tipo que as telas usam,
// venha ele da IA ou do quiz fixo do livro.
struct QuizQuestion: Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctIndex: Int

    var correctAnswer: String { options[correctIndex] }

    // Embaralha as opções (a IA costuma pôr a certa sempre no mesmo lugar)
    func shuffled() -> QuizQuestion {
        let correct = options[correctIndex]
        let mixed = options.shuffled()
        return QuizQuestion(question: question,
                            options: mixed,
                            correctIndex: mixed.firstIndex(of: correct) ?? 0)
    }
}

// MARK: - O formato que a IA preenche (@Generable)
// Com @Generable, o FoundationModels devolve a resposta já neste formato,
// em vez de um texto solto que a gente teria que "adivinhar".
// O @Guide explica cada campo para a IA e coloca limites (3 perguntas, 1 certa + 2 erradas).

@available(iOS 26, *)
@Generable
struct GeneratedQuiz {
    @Guide(description: "Exactly 3 multiple-choice questions about the book", .count(3))
    var questions: [GeneratedQuestion]
}

@available(iOS 26, *)
@Generable
struct GeneratedQuestion {
    @Guide(description: "A short question for a 10-year-old")
    var question: String

    // A IA escreve a resposta certa separada das erradas.
    // (Antes ela dava um número de posição, e às vezes apontava para a opção errada.)
    @Guide(description: "The correct answer, copied from the facts with the same names")
    var correctAnswer: String

    @Guide(description: "Exactly 2 short wrong answers", .count(2))
    var wrongAnswers: [String]

    // Converte para o tipo do app, descartando perguntas mal formadas
    // ou com resposta certa que NÃO está nos fatos do livro (a IA inventou).
    func asQuizQuestion(checkingWith livro: Livro) -> QuizQuestion? {
        let certa = correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let erradas = wrongAnswers.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let opcoes = [certa] + erradas

        guard !question.isEmpty,
              erradas.count == 2,
              !opcoes.contains(where: \.isEmpty),
              Set(opcoes.map(QuizCheck.normalized)).count == 3, // sem opções repetidas
              QuizCheck.isInFacts(certa, of: livro)
        else {
            print("Quiz: pergunta descartada (\(question) -> \(correctAnswer))")
            return nil
        }
        return QuizQuestion(question: question, options: opcoes, correctIndex: 0)
    }
}

// Confere se uma resposta está nos fatos do livro.
enum QuizCheck {
    // Minúsculas e sem acento: "João Romão" == "joao romao"
    static func normalized(_ texto: String) -> String {
        texto.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
    }

    // A resposta está nos fatos se aparece inteira neles,
    // ou se todas as palavras importantes dela (mais de 3 letras) aparecem.
    static func isInFacts(_ resposta: String, of livro: Livro) -> Bool {
        let fatos = normalized(livro.factsText)
        let alvo = normalized(resposta)
        if fatos.contains(alvo) { return true }

        let palavras = alvo
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 3 }
        return !palavras.isEmpty && palavras.allSatisfy { fatos.contains($0) }
    }
}
