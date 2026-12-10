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
