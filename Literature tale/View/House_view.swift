import SwiftUI

struct House_view: View {
    // Fica true quando o diálogo acaba e leva para a próxima cena
    @State private var irParaProximaCena = false

    // Falas desta cena. Para adicionar uma fala nova, é só acrescentar uma linha aqui.
    private let falas: [Fala] = [
        Fala(personagem: "Sunny", texto: "Hi! Welcome to my house."),
        Fala(personagem: "Sunny", texto: "I love reading here, next to the window."),
        Fala(personagem: "Sunny", texto: "Let's go to school? Tap the button to continue.")
    ]

    var body: some View {
        // Sem NavigationStack aqui: a House_view já está dentro do NavigationStack
        // da ContentView, então o .navigationDestination lá embaixo usa o stack de lá.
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

                // Personagem (bolinha amarela) + balão de fala
                Dialogo(falas: falas) {
                    irParaProximaCena = true
                }
                .position(x: largura * 0.3, y: altura * 0.72)
            }
        }
        .ignoresSafeArea()
        // Quando a última fala termina, vai para a próxima cena
        .navigationDestination(isPresented: $irParaProximaCena) {
            High_school_view()
        }
    }
}

#Preview(traits: .landscapeRight) {
    // O NavigationStack fica só no Preview, para testar a troca de cena
    NavigationStack {
        House_view()
    }
}
