import SwiftUI

/// Cartela de abertura de cena: texto no fundo preto com efeito de filme antigo.
/// Some sozinha depois de alguns segundos (ou com um toque) e vai para a próxima cena.
struct Cartela_view: View {
    var texto: String = "Colégio São Luzia, 1980"
    var duracao: Double = 3.5

    @State private var textoVisivel = false
    @State private var irParaProximaCena = false
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width

            ZStack {
                FundoFilme()

                Text(texto)
                    .font(.custom("Baskerville", size: largura * 0.042, relativeTo: .largeTitle))
                    .foregroundStyle(.white.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .opacity(textoVisivel ? 1 : 0)
                    .accessibilityAddTraits(.isHeader)
            }
            .contentShape(Rectangle())
            .onTapGesture { irParaProximaCena = true }
            .accessibilityAction(named: "Continue") { irParaProximaCena = true }
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .task {
            withAnimation(reduzirMovimento ? nil : .easeIn(duration: 1.2)) {
                textoVisivel = true
            }
            try? await Task.sleep(for: .seconds(duracao))
            irParaProximaCena = true
        }
        .navigationDestination(isPresented: $irParaProximaCena) {
            High_school_view()
        }
    }
}

#Preview(traits: .landscapeRight) {
    // O NavigationStack fica só no Preview, para testar a troca de cena
    NavigationStack {
        Cartela_view()
    }
}
