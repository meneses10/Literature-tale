import SwiftUI
 
struct Casa_atual_view: View {
    // As três partes da cena final, em ordem
    private enum Phase {
        case dialogue   // 1. conversa + o Edu pergunta por que o pai gostou do livro
        case dadAnswer  // 2. o pai responde (IA, ou resposta fixa)
        case ending     // 3. fala final do Edu (feliz ou surpreso, conforme o quiz)
    }
 
    @State private var phase: Phase = .dialogue
    @State private var dadAnswer = DadAnswerViewModel()
    @State private var endingLines: [Fala] = []
    @Environment(AppRouter.self) private var router
    @Environment(StoryProgress.self) private var progress
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
 
    private let book = Livro.Cortico
 
    // Falas provisórias: troque pelos textos da história.
    private var openingLines: [Fala] {
        [
            .pai("When I was a kid, a teacher showed me a book called O Cortiço."),
            .pai("I thought it would be boring... but it changed the way I saw the world."),
            .edu(DadAnswerViewModel.question(for: book))
        ]
    }
 
    // A fala final do Edu muda com o resultado do quiz da lousa
    private func makeEndingLines() -> [Fala] {
        let eduLine: Fala = progress.didWellOnQuiz
            ? .edu("I learned so much about O Cortiço! Maybe my book isn't a waste of time after all.",
                   expression: .happy)
            : .edu("Wow, there is so much I didn't know about that book! Maybe I should read mine to find out.",
                   expression: .surprised)
        return [
            eduLine,
            .pai("Give it a chance, Edu. Let's read it together.")
        ]
    }
 
    var body: some View {
        Dialogue_scene_view(background: "Casa_atual",
                            lines: phase == .ending ? endingLines : openingLines,
                            onFinish: advance) { size in
            let largura = size.width
            let altura = size.height
 
            Image("Janela2")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.28, height: altura * 0.27)
                .position(x: largura * 0.385, y: altura * 0.43)
 
            Image("Quadro_arte2")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.083, height: altura * 0.072)
                .position(x: largura * 0.742, y: altura * 0.374)
 
            Image("Quadro_arte")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.103, height: altura * 0.14)
                .position(x: largura * 0.86, y: altura * 0.372)
 
            Image("Tapete")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.2, height: altura * 0.175)
                .position(x: largura * 0.82, y: altura * 0.898)
 
            Image("Raio_sol")
                .resizable()
                .frame(width: largura * 0.67, height: altura * 0.70)
                .position(x: largura * 0.587, y: altura * 0.66)
                .allowsHitTesting(false)
        }
        // Na parte 2 o diálogo some e a resposta do pai aparece no lugar.
        // Na parte 3 ele volta do começo, já com as falas finais.
        .hidingDialogue(phase == .dadAnswer)
        .overlay {
            if phase == .dadAnswer {
                GeometryReader { geo in
                    Dad_answer_view(answer: dadAnswer) {
                        change(to: .ending)
                    }
                    .frame(width: geo.size.width * 0.85)
                    // Mesma posição do diálogo: preso embaixo, na altura do Edu
                    .padding(.bottom, geo.size.height * 0.06)
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
                }
                .ignoresSafeArea()
                .transition(.opacity)
            }
        }
        // Sem botão "voltar": não dá para voltar para a cartela sem querer
        .navigationBarBackButtonHidden(true)
        // A IA começa a pensar na resposta assim que a cena abre
        .onAppear { dadAnswer.prepare(book) }
    }
 
    // Chamado quando um bloco de falas termina
    private func advance() {
        if phase == .dialogue {
            change(to: .dadAnswer)
        } else {
            // Fim da história: volta para a tela inicial
            router.backToStart()
        }
    }
 
    private func change(to newPhase: Phase) {
        if newPhase == .ending {
            // Monta as falas finais uma vez só, com o resultado do quiz
            endingLines = makeEndingLines()
        }
        withAnimation(.easeInOut(duration: 0.3)) {
            phase = newPhase
        }
    }
}
 
#Preview(traits: .landscapeRight) {
    NavigationStack {
        Casa_atual_view()
    }
    .environment(AppRouter())
    .environment(StoryProgress())
}
 
