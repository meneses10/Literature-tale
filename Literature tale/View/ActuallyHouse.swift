import SwiftUI

// Última cena: tempos atuais, no quarto colorido da casa (Rua Rui Monte, 227).
// Usa a Dialogue_scene_view só com fundo e falas: é o fim da história, sem próxima cena.
struct Casa_atual_view: View {
    // Falas provisórias: troque pelos textos da história.
    private let lines: [Fala] = [
        .pai("When I was a kid, a teacher showed me a book called O Cortiço."),
        .pai("I thought it would be boring... but it changed the way I saw the world."),
        .edu("So maybe my book isn't a waste of time after all."),
        .pai("Give it a chance, Edu. Let's read it together.")
    ]
    var body: some View {
        Dialogue_scene_view(background: "Casa_atual", lines: lines)
            // Sem botão "voltar": não dá para voltar para a cartela sem querer
            .navigationBarBackButtonHidden(true)
    }
}

#Preview(traits: .landscapeRight) {
    NavigationStack {
        Casa_atual_view()
    }
}
