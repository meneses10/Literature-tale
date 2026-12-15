import SwiftUI

struct Cartela_view: View {
    var texto: String = "High School Santa Luzia, 1980"
    var duracao: Double = 3.5

    @State private var textoVisivel = false
    @State private var avancou = false
    @Environment(AppRouter.self) private var router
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
            .onTapGesture { avancar() }
            .accessibilityAction(named: "Continue") { avancar() }
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .task {
            withAnimation(reduzirMovimento ? nil : .easeIn(duration: 1.2)) {
                textoVisivel = true
            }
            // Se a tela sumir antes do tempo (ex.: voltou ao início), a espera é cancelada
            // e NÃO avança sozinho
            do {
                try await Task.sleep(for: .seconds(duracao))
            } catch {
                return
            }
            avancar()
        }
    }

    // Vai para a escola uma vez só (pelo toque ou pelo tempo, o que vier primeiro)
    private func avancar() {
        guard !avancou else { return }
        avancou = true
        router.go(to: .highSchool)
    }
}

#Preview(traits: .landscapeRight) {
    NavigationStack {
        Cartela_view()
    }
    .environment(AppRouter())
}
