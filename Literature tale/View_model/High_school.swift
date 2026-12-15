import SwiftUI

struct High_school: View {
    // As três partes da cena, em ordem
    private enum Fase {
        case dialogoInicio  // 1. conversa com o pai
        case lousa          // 2. zoom na lousa + explicação da IA (+ palavras difíceis)
        case quiz           // 3. ainda na lousa: quiz de 3 perguntas sobre o livro
        case dialogoFim     // 4. volta para a conversa com o pai
    }

    @State private var fase: Fase = .dialogoInicio
    @State private var narrador = Narrator()
    @State private var quiz = QuizViewModel()
    @Environment(AppRouter.self) private var router
    // Guarda o resultado do quiz para a fala final do Edu (cena ActuallyHouse)
    @Environment(StoryProgress.self) private var progress
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    private let livro = Livro.Cortico

    private let falasInicio: [Fala] = [
        .youngDad("This is the school where I studied, Edu."),
        .youngDad("It looks so old, Dad!"),
        .youngDad("Look at the blackboard. One day my teacher wrote about a book there...")
    ]
    private let falasFim: [Fala] = [
        .youngDad("That book changed the way I saw the world."),
        .youngDad("Maybe I should read my book after all.")
    ]
    private let centroDaLousa = UnitPoint(x: 0.49, y: 0.40)
    private let larguraDaLousa: CGFloat = 0.30

    // A explicação e o quiz acontecem na lousa (com zoom)
    private var naLousa: Bool { fase == .lousa || fase == .quiz }

    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width
            let altura = geo.size.height
            // Quanto a lousa precisa crescer para ocupar a largura da tela
            let zoom = 1 / larguraDaLousa

            ZStack {
                Color.black

                // Cenário: sala + lousa, com o efeito CRT nos dois
                ZStack {
                    Image("High_school")
                        .resizable()
                        .scaledToFill()
                        .frame(width: largura, height: altura)
                        .clipped()

                    Image("Lousa_preto_branco")
                        .resizable()
                        .scaledToFit()
                        .frame(width: largura * larguraDaLousa)
                        .position(x: largura * centroDaLousa.x, y: altura * centroDaLousa.y)
                }
                .frame(width: largura, height: altura)
                .accessibilityHidden(true)
                .efeitoCRT()
                // Zoom na lousa (com Reduce Motion ligado, não tem zoom, só fade)
                .scaleEffect(naLousa && !reduzirMovimento ? zoom : 1, anchor: centroDaLousa)

                // Diálogo com o pai (antes e depois da lousa)
                if !naLousa {
                    // Layout grande: o pai jovem (preto e branco) embaixo à esquerda,
                    // e o balão ao lado dele, sem cobrir a lousa
                    Dialogo(falas: fase == .dialogoInicio ? falasInicio : falasFim,
                            presentDayLayout: true,
                            balloonArea: PresentDayLayout.schoolBalloonArea) {
                        if fase == .dialogoInicio {
                            mudar(para: .lousa)
                        } else {
                            // Último diálogo do YoungDad acabou: vai para "Tempos atuais"
                            router.go(to: .paperCard)
                        }
                    }
                    // O .id faz o segundo bloco começar do zero (da primeira fala)
                    .id(fase)
                    // Ocupa a tela inteira (as posições ficam em PresentDayLayout, no Dialogo.swift)
                    .frame(width: largura, height: altura)
                    .transition(.opacity)
                }

                // A lousa em tela cheia: primeiro a explicação da IA, depois o quiz
                if naLousa {
                    ZStack {
                        if fase == .lousa {
                            ExplainBook(livro: livro, narrator: narrador) {
                                mudar(para: .quiz)
                            }
                            .transition(.opacity)
                        } else {
                            Quiz_view(livro: livro, quiz: quiz) {
                                progress.saveQuiz(score: quiz.score, total: quiz.questions.count)
                                mudar(para: .dialogoFim)
                            }
                            .transition(.opacity)
                        }
                    }
                    .transition(reduzirMovimento
                                ? .opacity
                                : .opacity.combined(with: .scale(scale: larguraDaLousa, anchor: centroDaLousa)))
                    .zIndex(1)
                }
            }
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .onAppear{
            narrador.prepare(livro)
        }
        // O quiz começa a ser gerado quando a explicação termina
        // (assim as duas não disputam a IA ao mesmo tempo)
        .onChange(of: narrador.finished) { _, terminou in
            if terminou {
                quiz.prepare(livro)
            }
        }
    }

    // Troca de fase com a mesma animação do zoom da About me
    private func mudar(para novaFase: Fase) {
        withAnimation(.easeInOut(duration: reduzirMovimento ? 0.3 : 0.8)) {
            fase = novaFase
        }
    }
}

#Preview(traits: .landscapeRight) {
    // O NavigationStack fica só no Preview, para testar a troca de cena
    NavigationStack {
        High_school()
    }
    .environment(AppRouter())
    .environment(StoryProgress())
}
