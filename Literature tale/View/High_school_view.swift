import SwiftUI

struct High_school_view: View {
    @State private var irParaProximaCena = false
    @State private var dialogoFinal = false
    @Environment(\.accessibilityReduceMotion) var reduzirMovimento
    @State private var zoomLousa: Bool = false
    private let fala_personagem:[Fala] = [
        .pai("I never see this book, but I think interesting this book cover"),
        .pai("I think it’s worth looking into him.")
    ]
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
                Image("Lousa_preto_branco")
                    .position(x: largura * 0.5, y: altura * 0.46)
                Dialogo(falas: fala_personagem) {
                    irParaProximaCena = true
                    
                }
                
                .frame(width: largura * 0.85)
                .position(x: largura * 0.5, y: altura * 0.7)
                if zoomLousa{
                    ExplainBook(livro: .Cortico, narrator: Narrator()){
                        withAnimation(.easeInOut(duration: 0.8)) {
                            zoomLousa = false
                            dialogoFinal = true
                        }
                                          }
                    }
                    
                }
            }
            .ignoresSafeArea()
        }
    }
    
    #Preview(traits: .landscapeRight) {
        High_school_view()
    }
