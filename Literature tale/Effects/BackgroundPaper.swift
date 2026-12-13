import SwiftUI

/// Fundo de papel antigo (sépia, granulado animado e vinheta escura nos cantos).
/// Uso: `FundoPapel()` dentro de um ZStack, ou `.fundoPapel()` em qualquer view.
/// Funciona igual ao FundoFilme, só que com o shader `papelAntigo`.
struct FundoPapel: View {
    var intensidade: Double = 1.0
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var inicio = Date.now

    var body: some View {
        GeometryReader { geo in
          
            TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: reduzirMovimento)) { contexto in
                let tempo = reduzirMovimento
                    ? 0
                    : contexto.date.timeIntervalSince(inicio).truncatingRemainder(dividingBy: 3600)

                Rectangle()
                    .fill(.black)
                    .colorEffect(
                        ShaderLibrary.papelAntigo(
                            .float2(geo.size),
                            .float(tempo),
                            .float(intensidade)
                        )
                    )
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

extension View {
    /// Coloca o fundo de papel antigo atrás da view.
    func fundoPapel(intensidade: Double = 1.0) -> some View {
        background(FundoPapel(intensidade: intensidade))
    }
}

#Preview(traits: .landscapeRight) {
    FundoPapel()
}
