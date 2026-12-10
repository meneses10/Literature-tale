import SwiftUI

struct House_view: View {
    // Fica true quando o diálogo acaba e leva para a próxima cena
    @State private var irParaProximaCena = false

    // Falas desta cena. Para adicionar uma fala nova, é só acrescentar uma linha aqui:
    // .edu("...") para o Edu (bolinha amarela, esquerda) e .pai("...") para o pai (bolinha vermelha, direita).
    private let falas: [Fala] = [
        .edu("I still don't believe my teacher gave me this book."),
        .edu("I think I'll give this book to someone else."),
        .pai("That's a waste of time...")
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

                // Edu (esquerda) e o pai (direita) + balão de fala
                Dialogo(falas: falas) {
                    irParaProximaCena = true
                }
                .frame(width: largura * 0.85)
                .position(x: largura * 0.5, y: altura * 0.7)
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
