import SwiftUI
 
struct Dialogue_scene_view<Decoration: View, Destination: View>: View {
    let background: String
    let lines: [Fala]
    let decoration: (CGSize) -> Decoration
    let nextScene: () -> Destination
    let hasNextScene: Bool
    let onFinish: () -> Void
 
    // Opcional (ver `hidingDialogue` no fim do arquivo).
    // Quando o diálogo volta a aparecer, ele começa de novo da primeira fala.
    private var dialogueHidden = false
 
    @State private var goToNextScene = false
 
    init(background: String,
         lines: [Fala],
         @ViewBuilder decoration: @escaping (CGSize) -> Decoration,
         @ViewBuilder nextScene: @escaping () -> Destination) {
        self.background = background
        self.lines = lines
        self.decoration = decoration
        self.nextScene = nextScene
        self.hasNextScene = true
        self.onFinish = {}
    }
 
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
 
            ZStack {
                // 1. Fundo
                Image(background)
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
                    .accessibilityHidden(true)
 
                // 2. Objetos próprios de cada cena (decorativos: o VoiceOver pula)
                decoration(geo.size)
                    .accessibilityHidden(true)
 
                // 3. Personagens + balão de fala
                if !dialogueHidden {
                    Dialogo(falas: lines) {
                        if hasNextScene {
                            goToNextScene = true
                        } else {
                            onFinish()
                        }
                    }
                    .frame(width: width * 0.85)
                    // Preso embaixo da tela: a fileira do Edu e do pai não pula
                    // quando o balão muda de tamanho; o balão do Edu cresce para cima.
                    .padding(.bottom, height * 0.06)
                    .frame(width: width, height: height, alignment: .bottom)
                    .transition(.opacity)
                }
            }
        }
        .ignoresSafeArea()
        .navigationDestination(isPresented: $goToNextScene) {
            nextScene()
        }
    }
}
 
extension Dialogue_scene_view {
    // Esconde o diálogo (ex.: enquanto outra coisa aparece no lugar dele)
    func hidingDialogue(_ hidden: Bool) -> Self {
        var copy = self
        copy.dialogueHidden = hidden
        return copy
    }
}
 
// Atalho para cenas só com fundo e falas, sem objetos e sem próxima cena
// (ex.: a última cena da história).
extension Dialogue_scene_view where Decoration == EmptyView, Destination == EmptyView {
    init(background: String, lines: [Fala], onFinish: @escaping () -> Void = {}) {
        self.background = background
        self.lines = lines
        self.decoration = { _ in EmptyView() }
        self.nextScene = { EmptyView() }
        self.hasNextScene = false
        self.onFinish = onFinish
    }
}
 
// Atalho para a última cena COM objetos: fundo, objetos e falas, sem próxima cena.
extension Dialogue_scene_view where Destination == EmptyView {
    init(background: String,
         lines: [Fala],
         onFinish: @escaping () -> Void = {},
         @ViewBuilder decoration: @escaping (CGSize) -> Decoration) {
        self.background = background
        self.lines = lines
        self.decoration = decoration
        self.nextScene = { EmptyView() }
        self.hasNextScene = false
        self.onFinish = onFinish
    }
}
 
#Preview(traits: .landscapeRight) {
    NavigationStack {
        Dialogue_scene_view(background: "Casa_atual", lines: [
            .edu("Hi, Dad!"),
            .pai("Hi, Edu!")
        ])
    }
}
 
 
