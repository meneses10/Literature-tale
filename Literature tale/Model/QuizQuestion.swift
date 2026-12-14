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
// O @Guide explica cada campo para a IA e coloca limites (3 perguntas, 3 opções, índice 0 a 2).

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

    @Guide(description: "Exactly 3 short answer options; only one is correct", .count(3))
    var options: [String]

    @Guide(description: "The position (0, 1 or 2) of the correct option", .range(0...2))
    var correctIndex: Int

    // Converte para o tipo do app, descartando perguntas mal formadas
    var asQuizQuestion: QuizQuestion? {
        guard !question.isEmpty, options.count == 3, (0...2).contains(correctIndex) else { return nil }
        return QuizQuestion(question: question, options: options, correctIndex: correctIndex)
    }
}
