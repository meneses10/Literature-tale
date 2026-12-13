import SwiftUI

/// Cartela clara (papel antigo): textos que vão trocando no meio da tela e um botão de play embaixo.
/// Cada toque no play mostra o próximo texto. Depois do último, vai para a próxima cena.
struct Cartela_papel_view: View {
    @State private var indice = 0
    @State private var textoVisivel = false
    @State private var irParaProximaCena = false
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    // Os textos, em ordem. Para acrescentar outro, é só colocar mais uma linha aqui.
    private let textInTransition: [String] = [
        "Tempos atuais",
        "Street Rui Monte, 227"
    ]

    // true quando está mostrando o último texto da lista
    private var ehUltimo: Bool { indice >= textInTransition.count - 1 }

    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width
            let altura = geo.size.height

            ZStack {
                // Fica fora do texto, então não muda quando o texto troca
                FundoPapel()

                Text(textInTransition[indice])
                    .font(.custom("Baskerville", size: largura * 0.042, relativeTo: .largeTitle))
                    .foregroundStyle(.black.opacity(0.88))
                    .multilineTextAlignment(.center)
                    // Cada índice vira um Text "novo": o antigo some e o novo aparece com fade
                    .id(indice)
                    .transition(.opacity)
                    .opacity(textoVisivel ? 1 : 0)
                    .position(x: largura * 0.5, y: altura * 0.52)
                    .accessibilityAddTraits(.isHeader)

                // Botão de play: meio transparente, para o granulado do papel aparecer através dele
                Button(action: avancar) {
                    Image(systemName: "play.fill")
                        .font(.system(size: largura * 0.014, weight: .bold))
                        .foregroundStyle(.white.opacity(0.9))
                        .frame(width: largura * 0.124, height: largura * 0.078)
                        .background(Color.corFonteInicio.opacity(0.55), in: Capsule())
                }
                .opacity(textoVisivel ? 1 : 0)
                .position(x: largura * 0.5, y: altura * 0.78)
                .accessibilityLabel("Continue")
                .accessibilityHint(ehUltimo ? "Goes to the next scene" : "Shows the next text")
            }
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .task {
            // O primeiro texto e o botão aparecem devagar (sem animação com Reduzir Movimento)
            withAnimation(reduzirMovimento ? nil : .easeIn(duration: 1.2)) {
                textoVisivel = true
            }
        }
        .navigationDestination(isPresented: $irParaProximaCena) {
            // Troque pela próxima cena da história
            Text("Next scene")
        }
    }

    // Toque no play: mostra o próximo texto ou, se for o último, vai para a próxima cena
    private func avancar() {
        guard !ehUltimo else {
            irParaProximaCena = true
            return
        }

        withAnimation(.easeInOut(duration: reduzirMovimento ? 0.3 : 0.8)) {
            indice += 1
        }

        // O foco do VoiceOver fica no botão, então anunciamos o texto novo
        AccessibilityNotification.Announcement(textInTransition[indice]).post()
    }
}

#Preview(traits: .landscapeRight) {
    // O NavigationStack fica só no Preview, para testar a troca de cena
    NavigationStack {
        Cartela_papel_view()
    }
}
