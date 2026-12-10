import SwiftUI

/// Aplica o efeito de tela CRT (animado) em qualquer view.
/// Uso: `.efeitoCRT()` ou `.efeitoCRT(intensidade: 0.6)`
struct EfeitoCRT: ViewModifier {
    var intensidade: Double = 1.0
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var inicio = Date.now

    func body(content: Content) -> some View {
        GeometryReader { geo in
            // Com Reduzir Movimento ativo a animação para (fica um quadro fixo)
            TimelineView(.animation(paused: reduzirMovimento)) { contexto in
                let tempo = reduzirMovimento ? 0 : contexto.date.timeIntervalSince(inicio)
                content
                    .layerEffect(
                        ShaderLibrary.crtEffect(
                            .float2(geo.size),
                            .float(tempo),
                            .float(intensidade)
                        ),
                        maxSampleOffset: CGSize(width: 8, height: 8)
                    )
            }
        }
    }
}

extension View {
    func efeitoCRT(intensidade: Double = 1.0) -> some View {
        modifier(EfeitoCRT(intensidade: intensidade))
    }
}
