import SwiftUI

struct House_view: View {
    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width
            let altura = geo.size.height
            
            ZStack {
                Image("Sala_moderna")
                    .resizable()
                    .scaledToFill()
                    .frame(width: largura, height: altura)
                    .clipped()
                    .accessibilityHidden(true)
                
                Image("Janela2")
                    .resizable()
                    .scaledToFit()
                    .frame(width: largura * 0.28, height: altura * 0.27)
                    .position(x: largura * 0.385, y: altura * 0.43)
                    .accessibilityHidden(true)
                
                Image("Quadro_arte2")
                    .resizable()
                    .scaledToFit()
                    .frame(width: largura * 0.083, height: altura * 0.072)
                    .position(x: largura * 0.742, y: altura * 0.374)
                    .accessibilityHidden(true)
                
                Image("Quadro_arte")
                    .resizable()
                    .scaledToFit()
                    .frame(width: largura * 0.103, height: altura * 0.14)
                    .position(x: largura * 0.86, y: altura * 0.372)
                    .accessibilityHidden(true)
                
                Image("Tapete")
                    .resizable()
                    .scaledToFit()
                    .frame(width: largura * 0.2, height: altura * 0.175)
                    .position(x: largura * 0.82, y: altura * 0.898)
                    .accessibilityHidden(true)
                Image("Raio_sol")
                    .resizable()
                    .frame(width: largura * 0.67, height: altura * 0.70)
                    .position(x: largura * 0.587, y: altura * 0.66)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                
            }
        }
        .ignoresSafeArea()
    }
}

#Preview(traits: .landscapeRight) {
    House_view()
}
