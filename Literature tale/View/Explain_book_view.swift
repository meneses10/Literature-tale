import SwiftUI

// A lousa em tela cheia, depois do zoom.
// Mostra o título do livro e a explicação aparecendo aos poucos (vinda da NarradorIA).
// Quando a explicação termina, aparece o botão "Continue", que chama `aoTerminar`.
struct ExplainBook: View {
    let livro: Livro
    let narrator: Narrator
    let aoTerminar: () -> Void

    var body: some View {
        GeometryReader { geo in
            let largura = geo.size.width
            let altura = geo.size.height

            ZStack {
                Color.black

                Image("Lousa_preto_branco")
                    .resizable()
                    .frame(width: largura, height: altura)
                    .efeitoCRT(intensidade: 0.5)
                    .accessibilityHidden(true)

                VStack(spacing: altura * 0.03) {
                    Text(livro.title)
                        .font(.custom("ChalkboardSE-Bold", size: largura * 0.045, relativeTo: .largeTitle))
                        .accessibilityAddTraits(.isHeader)

                    

                    if narrator.text.isEmpty {
                        ProgressView("The teacher is writing...")
                            .tint(.black)
                            .font(.custom("ChalkboardSE-Regular", size: largura * 0.02, relativeTo: .body))
                    } else {
                        Text(narrator.text)
                            .font(.custom("ChalkboardSE-Regular", size: largura * 0.027, relativeTo: .title2))
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)
                            .animation(.easeOut(duration: 0.2), value: narrator.text)
                    }

                    if narrator.finished
                    {
                        Button(action: aoTerminar) {
                            Text("Continue")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 220, height: 60)
                                .background(Color.corFonteInicio, in: Capsule())
                                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                        }
                        .accessibilityHint("Goes back to the conversation")
                        .transition(.opacity)
                    }
                }
                .foregroundStyle(.black)
                .frame(width: largura * 0.72, height: altura * 0.75)
                .position(x: largura * 0.5, y: altura * 0.5)
                .animation(.easeInOut, value: narrator.finished)
            }
        }
        .ignoresSafeArea()
   
        .task {
            await narrator.explicar(livro)
        }
        // Com VoiceOver, lê a explicação inteira quando ela fica pronta
        .onChange(of: narrator.finished) { _, terminou in
            if terminou {
                AccessibilityNotification.Announcement(narrator.text).post()
            }
        }
    }
}

#Preview(traits: .landscapeRight) {
    ExplainBook(livro: .Cortico, narrator: Narrator()) {
        print("Voltar para o diálogo")
    }
}
