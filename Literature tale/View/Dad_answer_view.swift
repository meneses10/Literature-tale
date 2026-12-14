import SwiftUI

// A resposta do pai (gerada pela IA) para a pergunta do Edu, na cena final.
// Usa o mesmo balão com retrato do Dialogo, para parecer uma fala normal do pai,
// mas o texto vai aparecendo aos poucos enquanto a IA escreve.
struct Dad_answer_view: View {
    let answer: DadAnswerViewModel
    let aoTerminar: () -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: 18) {
            // Balão do pai com o retrato (lado direito)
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

            // Edu ouvindo (mais apagado). O pai aparece só no retrato do balão.
            HStack(alignment: .bottom) {
                PersonagemBolinha(personagem: .edu)
                    .opacity(0.55)
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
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
        .frame(width: 1000)
    }
    .onAppear { resposta.prepare(.Cortico) }
}
