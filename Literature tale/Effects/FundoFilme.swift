import SwiftUI

/// Fundo preto com efeito de filme antigo (granulado, riscos, flicker e vinheta).
/// Uso: `FundoFilme()` dentro de um ZStack, ou `.fundoFilme()` em qualquer view.
struct FundoFilme: View {
    var intensidade: Double = 1.0
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var inicio = Date.now

    var body: some View {
        GeometryReader { geo in
            ZStack{
                TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: reduzirMovimento)) { contexto in
                    let tempo = reduzirMovimento
                    ? 0
                    : contexto.date.timeIntervalSince(inicio).truncatingRemainder(dividingBy: 3600)
                    Rectangle()
                        .fill(.black)
                        .colorEffect(
                            ShaderLibrary.filmeAntigo(
                                .float2(geo.size),
                                .float(tempo),
                                .float(intensidade)
                            )
                        )
                }
                

            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

extension View {
    /// Coloca o fundo de filme antigo atrás da view.
    func fundoFilme(intensidade: Double = 1.0) -> some View {
        background(FundoFilme(intensidade: intensidade))
    }
}

#Preview(traits: .landscapeRight) {
    FundoFilme()
}
