import SwiftUI

struct Casa_atual_view: View {
    @Environment(AppRouter.self) private var router

    // Falas provisórias: troque pelos textos da história.
    private let lines: [Fala] = [
        .pai("When I was a kid, a teacher showed me a book called O Cortiço."),
        .pai("I thought it would be boring... but it changed the way I saw the world."),
        .edu("So maybe my book isn't a waste of time after all."),
        .pai("Give it a chance, Edu. Let's read it together.")
    ]

    var body: some View {
        Dialogue_scene_view(background: "Casa_atual", lines: lines, onFinish: { router.backToStart() }) { size in
            let largura = size.width
            let altura = size.height
 
            Image("Janela2")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.28, height: altura * 0.27)
                .position(x: largura * 0.385, y: altura * 0.43)
 
            Image("Quadro_arte2")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.083, height: altura * 0.072)
                .position(x: largura * 0.742, y: altura * 0.374)
 
            Image("Quadro_arte")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.103, height: altura * 0.14)
                .position(x: largura * 0.86, y: altura * 0.372)
 
            Image("Tapete")
                .resizable()
                .scaledToFit()
                .frame(width: largura * 0.2, height: altura * 0.175)
                .position(x: largura * 0.82, y: altura * 0.898)
 
            Image("Raio_sol")
                .resizable()
                .frame(width: largura * 0.67, height: altura * 0.70)
                .position(x: largura * 0.587, y: altura * 0.66)
                .allowsHitTesting(false)
        }
        // Sem botão "voltar": não dá para voltar para a cartela sem querer
        .navigationBarBackButtonHidden(true)
    }
}
 
#Preview(traits: .landscapeRight) {
    NavigationStack {
        Casa_atual_view()
    }
    .environment(AppRouter())
}
 
