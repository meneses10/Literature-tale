import Observation

@Observable
final class StoryProgress {
    var quizScore = 0
    var quizTotal = 0

    // "Foi bem" = acertou pelo menos 2 de 3
    var didWellOnQuiz: Bool {
        quizTotal > 0 && quizScore * 3 >= quizTotal * 2
    }

    func saveQuiz(score: Int, total: Int) {
        quizScore = score
        quizTotal = total
    }
}
