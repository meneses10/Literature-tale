import SwiftUI

struct House_view: View {
    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let largura = geo.size.width
                let altura = geo.size.height

                ZStack {
                    Image("Casa_atual")
                        .resizable()
                        .scaledToFill()
                        .frame(width: largura, height: altura)
                        .clipped()
                        .accessibilityHidden(true)

                    Image("Janela2")
                        .resizable()
                        .scaledToFit()
                        .frame(width: largura * 0.28, height: altura * 0.261)
                        .position(x: largura * 0.384, y: altura * 0.431)
                        .accessibilityHidden(true)

                    Image("Arte1") // quadro pequeno
                        .resizable()
                        .scaledToFit()
                        .frame(width: largura * 0.083, height: altura * 0.072)
                        .position(x: largura * 0.742, y: altura * 0.378)
                        .accessibilityHidden(true)

                    Image("Arte2") // quadro grande
                        .resizable()
                        .scaledToFit()
                        .frame(width: largura * 0.103, height: altura * 0.139)
                        .position(x: largura * 0.861, y: altura * 0.375)
                        .accessibilityHidden(true)

                    Image("Tapete")
                        .resizable()
                        .scaledToFit()
                        .frame(width: largura * 0.20, height: altura * 0.174)
                        .position(x: largura * 0.783, y: altura * 0.90)
                        .accessibilityHidden(true)
                }
            }
            .ignoresSafeArea()
        }
    }
}

#Preview(traits: .landscapeRight) {
    House_view()
}
