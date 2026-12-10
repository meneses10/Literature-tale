import SwiftUI

struct High_school_view: View {
    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width
            let altura = geo.size.height

            ZStack {
                Color.black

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
