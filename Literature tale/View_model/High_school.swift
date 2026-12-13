import SwiftUI

struct High_school: View {
    // As três partes da cena, em ordem
    private enum Fase {
        case dialogoInicio  // 1. conversa com o pai
        case lousa          // 2. zoom na lousa + explicação da IA
        case dialogoFim     // 3. volta para a conversa com o pai
    }

    @State private var fase: Fase = .dialogoInicio
    @State private var narrador = Narrator()
    // Fica true quando o último diálogo do YoungDad termina e leva para a transição
    @State private var irParaProximaCena = false
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    private let livro = Livro.Cortico

    private let falasInicio: [Fala] = [
        .younDad("This is the school where I studied, Edu."),
        .younDad("It looks so old, Dad!"),
        .younDad("Look at the blackboard. One day my teacher wrote about a book there...")
    ]
    private let falasFim: [Fala] = [
        .younDad("That book changed the way I saw the world."),
        .younDad("Maybe I should read my book after all.")
    ]
    private let centroDaLousa = UnitPoint(x: 0.49, y: 0.40)
    private let larguraDaLousa: CGFloat = 0.30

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
                .scaleEffect(fase == .lousa && !reduzirMovimento ? zoom : 1, anchor: centroDaLousa)

                // Diálogo com o pai (antes e depois da lousa)
                if fase != .lousa {
                    Dialogo(falas: fase == .dialogoInicio ? falasInicio : falasFim) {
                        if fase == .dialogoInicio {
                            mudar(para: .lousa)
                        } else {
                            // Último diálogo do YoungDad acabou: vai para "Tempos atuais"
                            irParaProximaCena = true
                        }
                    }
                    // O .id faz o segundo bloco começar do zero (da primeira fala)
                    .id(fase)
                    .frame(width: largura * 0.85)
                    .position(x: largura * 0.5, y: altura * 0.7)
                    .transition(.opacity)
                }

                // A lousa em tela cheia com a explicação da IA
                if fase == .lousa {
                    ExplainBook(livro: livro, narrator: narrador) {
                        mudar(para: .dialogoFim)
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
        // Transição de papel antigo: "Tempos atuais" → "Street Rui Monte, 227"
        .navigationDestination(isPresented: $irParaProximaCena) {
            Cartela_papel_view()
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
}
