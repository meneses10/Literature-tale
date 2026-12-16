import SwiftUI

// Tamanho da tela onde o app foi desenhado no Figma (iPad Pro 11", deitado).
// Todos os SVGs de fundo (Casa moderna, Tela de início...) têm 1194 x 834.
enum DesignSize {
    static let width: CGFloat = 1194
    static let height: CGFloat = 834
}

// "Palco" do app: a história é montada SEMPRE em 1194 x 834 (igual ao Figma)
// e depois o palco inteiro cresce ou diminui para caber no iPad.
// Assim, em qualquer iPad, os objetos (janela, quadros, tapete, lousa, balões,
// botões e textos) ficam no mesmo lugar e no mesmo tamanho em relação ao fundo.
struct DesignStage<Content: View>: View {
    // Quanto do palco pode ser cortado nas bordas para não sobrar faixa preta.
    // 1.12 = pode cortar até ~12%. No iPad 13" corta só ~3,5% de cada lado.
    var maxCrop: CGFloat = 1.12
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { geo in
            // fitScale: o palco cabe inteiro (pode sobrar faixa preta)
            let fitScale = min(geo.size.width / DesignSize.width,
                               geo.size.height / DesignSize.height)
            // fillScale: o palco cobre a tela toda (corta um pouco das bordas)
            let fillScale = max(geo.size.width / DesignSize.width,
                                geo.size.height / DesignSize.height)
            // Usa o "cobrir a tela", mas sem cortar demais
            // (numa janela estreita do iPadOS 26 aparecem faixas pretas)
            let scale = min(fillScale, fitScale * maxCrop)

            content
                .frame(width: DesignSize.width, height: DesignSize.height)
                .scaleEffect(scale)
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
        }
        .background(Color.black)
        .ignoresSafeArea()
    }
}
