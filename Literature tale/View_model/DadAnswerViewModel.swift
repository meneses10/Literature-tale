import FoundationModels
import SwiftUI
 
// ViewModel da resposta do pai na cena final.
// O Edu pergunta "por que você gostou do livro?" e o pai responde "no estilo dele",
// com o FoundationModels. Mesmo padrão do Narrator: começa cedo, vigia de 15 s
// esperando a primeira palavra, e resposta fixa se a IA falhar.
@Observable
final class DadAnswerViewModel {
    var answer = ""
    var finished = false
 
    private let timeout: Duration = .seconds(15)
    private let maxTokens = 120
    private let temperature = 0.6 // um pouco mais solto: é a "voz" do pai
    private var generation: Task<Void, Never>?
 
    // A pergunta do Edu (também vira a última fala dele antes da resposta)
    static func question(for livro: Livro) -> String {
        "Dad, why did you like \(livro.title) so much?"
    }
 
    // Resposta fixa, usada quando a IA não está disponível ou demora demais
    static func fallbackAnswer(for livro: Livro) -> String {
        "When I was a kid, my teacher wrote about \(livro.title) on the blackboard, and back then I didn't get everything. " +
        "But the older I got, the more I understood it, and its characters still make me curious, a little angry and even fascinated! " +
        "That's why I want you to give your book a chance, Edu."
    }
 
    func prepare(_ livro: Livro) {
        guard generation == nil else { return }
        answer = ""
        finished = false
 
        generation = Task {
            await generate(livro)
            finish(livro)
        }
 
        Task {
            try? await Task.sleep(for: timeout)
            if answer.isEmpty && !finished {
                print("Dad: a IA demorou demais, usando a resposta fixa.")
                generation?.cancel()
            }
        }
    }
 
    private func generate(_ livro: Livro) async {
        guard Authentication.estaDisponivel, #available(iOS 26, *) else { return }
 
        do {
            let modelo = SystemLanguageModel(guardrails: .permissiveContentTransformations)
            let sessao = LanguageModelSession(model: modelo, instructions: Instructions.dadBehavior)
            let opcoes = GenerationOptions(temperature: temperature, maximumResponseTokens: maxTokens)
            let pergunta = Self.question(for: livro)
            let fluxo = sessao.streamResponse(to: Instructions.dadPrompt(question: pergunta, about: livro),
                                              options: opcoes)
 
            for try await parcial in fluxo {
                answer = parcial.content
            }
        } catch {
            print("Dad: erro ao gerar a resposta: \(error)")
            answer = ""
        }
    }
 
    private func finish(_ livro: Livro) {
        if answer.isEmpty {
            answer = Self.fallbackAnswer(for: livro)
        }
        finished = true
    }
}
 
