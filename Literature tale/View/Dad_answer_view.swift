import SwiftUI

struct Dad_answer_view: View {
    let answer: DadAnswerViewModel
    let aoTerminar: () -> Void
 
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
 
            ZStack(alignment: .topLeading) {
                // Edu grande, ouvindo (mais apagado), encostado embaixo
                PersonagemBolinha(personagem: .edu, height: height * PresentDayLayout.characterHeight)
                    .opacity(0.55)
                    .padding(.leading, width * PresentDayLayout.sideMargin)
                    .frame(width: width, height: height, alignment: .bottomLeading)
 
                // Balão do pai com o retrato: embaixo, à direita (igual no diálogo)
                PortraitBalloon(personagem: .pai, portrait: Personagem.pai.portrait ?? "Dad_portrait") {
                    if answer.answer.isEmpty {
                        ProgressView("Dad is thinking...")
                            .tint(.black)
                            .foregroundStyle(.black)
                            .font(.system(size: 22))
                    } else {
                        Text(answer.answer)
                            .font(.system(size: 26))
                            .foregroundStyle(.black)
                            .fixedSize(horizontal: false, vertical: true)
                            .animation(.easeOut(duration: 0.2), value: answer.answer)
                    }
                } nextButton: {
                    if answer.finished {
                        Button(action: aoTerminar) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 52, height: 52)
                                .background(Color.portraitPurple, in: Circle())
                        }
                        .accessibilityLabel("Next line")
                        .accessibilityHint("Shows the next line of the conversation")
                        .transition(.opacity)
                    }
                }
                .animation(.easeInOut, value: answer.finished)
                .padding(.trailing, width * PresentDayLayout.sideMargin)
                .padding(.bottom, PresentDayLayout.portraitBalloonBottom)
                .frame(width: width, height: height, alignment: .bottomTrailing)
            }
        }
        .accessibilityAction(.magicTap) {
            if answer.finished { aoTerminar() }
        }
        // VoiceOver lê a resposta inteira quando ela fica pronta
        .onChange(of: answer.finished) { _, terminou in
            if terminou {
                AccessibilityNotification.Announcement("Dad: \(answer.answer)").post()
            }
        }
    }
}
 
#Preview(traits: .landscapeRight) {
    let resposta = DadAnswerViewModel()
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        Dad_answer_view(answer: resposta) {
            print("Próxima fala")
        }
    }
    .onAppear { resposta.prepare(.Cortico) }
}
 
