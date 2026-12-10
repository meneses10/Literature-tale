import SwiftUI

struct High_school_view: View {
    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width
            let altura = geo.size.height

            ZStack {
                // Fundo preto: evita as faixas brancas nas bordas
                Color.black

                // Exporte a sala do Figma SEM os efeitos e salve como "High_school"
                Image("High_school")
                    .resizable()
                    .scaledToFill()
                    .frame(width: largura, height: altura)
                    .clipped()
                    .accessibilityHidden(true)
                    .efeitoCRT()
            }
        }
        .ignoresSafeArea()
    }
}

#Preview(traits: .landscapeRight) {
    High_school_view()
}
