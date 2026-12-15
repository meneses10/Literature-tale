import SwiftUI
 
struct House_view: View {
    @Environment(AppRouter.self) private var router
 
  
    private let falas: [Fala] = [
        .edu("I still don't believe my teacher gave me this book."),
        .edu("I think I'll give this book to someone else."),
        .edu("That's a waste of time..."),
        .pai("My son, you don't undestand a importance to book in your life."),
        .pai("In my time, that is other thing......"),
        .pai("")

    ]
 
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
 
                // Edu (esquerda) e o pai (direita) + balão de fala
                Dialogo(falas: falas, presentDayLayout: true) { //O primeiro falas é refêrencia ao arquivo DIALOGO com a variável Fala que 'carrega' atributos de do arquivo FALA
                    router.go(to: .schoolCard)
                }
                // Ocupa a tela inteira: as posições (Edu grande embaixo, balão no alto)
                // ficam em PresentDayLayout, no arquivo Dialogo.swift
                .frame(width: largura, height: altura)
            }
        }
        .ignoresSafeArea()
    }
}
 
#Preview(traits: .landscapeRight) {
    // O NavigationStack fica só no Preview, para testar a troca de cena
    NavigationStack {
        House_view()
    }
    .environment(AppRouter())
}
 
