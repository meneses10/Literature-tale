import SwiftUI

struct High_school_view: View {
    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width
            let altura = geo.size.height

            ZStack {
                // Fundo preto: evita as faixas brancas nas bordas
                Color.black
                Image("Ensino_medio")
                    .resizable()
                    .scaledToFill()
                    .frame(width: largura, height: altura)
                    .clipped()
                    .accessibilityHidden(true)
                    .efeitoCRT()
                
                Image("Lousa_preto_branco")
                    .position(x:largura * 0.49 , y: altura * 0.43)
                
                Text("OPEN YOUR BOOKS")
                    .position(x:largura * 0.49 , y: altura * 0.36)
                    .font(.system(size: 28))
                    .bold()
                Image("Livro_antigamente")
                    .position(x:largura * 0.49 , y: altura * 0.43)
            }
        }
        .ignoresSafeArea()
    }
}

#Preview(traits: .landscapeRight) {
    High_school_view()
}
