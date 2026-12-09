import SwiftUI

struct About_me_view: View {
    var body: some View {
        ZStack {
            Image("About_me")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)

            Text("""
                Hello, my name is Carlos Eduardo and I am from Fortaleza, CE. \
                I study at the Federal Institute of Ceará and I am an iOS developer at the Apple Developer Academy.

                This is my project for the Swift Student Challenge. I drew inspiration from my parents' history with education, as well as from books that left a mark on me.

                I was also inspired by the ideas of Paulo Freire and the philosopher Leandro Karnal on the role of parents in education.

                "The child is the architect of their own life."
                — Paulo Freire
                """)
                .font(.system(size: 30))
                .bold()
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .frame(width: 600)
        }
    }
}

#Preview(traits: .landscapeRight) {
    About_me_view()
}
