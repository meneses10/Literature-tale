import SwiftUI

// A resposta do pai (gerada pela IA) para a pergunta do Edu, na cena final.
// Usa o mesmo balão e as mesmas bolinhas do Dialogo, para parecer uma fala normal,
// mas o texto vai aparecendo aos poucos enquanto a IA escreve.
struct Dad_answer_view: View {
    let answer: DadAnswerViewModel
    let aoTerminar: () -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: 18) {
            // Balão do pai (lado direito)
            VStack(alignment: .leading, spacing: 8) {
                Text(Personagem.pai.nome)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.corFonteInicio)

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
            }
            .accessibilityElement(children: .combine)
            .padding(.horizontal, 28)
            .padding(.top, 22)
            .padding(.bottom, 52)
            .frame(width: 520, alignment: .leading)
            .background {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(.white)
                    RabinhoDoBalao()
                        .fill(.white)
                        .frame(width: 40, height: 34)
                        .scaleEffect(x: -1)
                        .offset(x: 22, y: 10)
                }
                .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
            }
            .overlay(alignment: .bottomTrailing) {
                if answer.finished {
                    Button(action: aoTerminar) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 52, height: 52)
                            .background(Color.corFonteInicio, in: Circle())
                    }
                    .padding(12)
                    .accessibilityLabel("Next line")
                    .accessibilityHint("Shows the next line of the conversation")
                    .transition(.opacity)
                }
            }
            .padding(.trailing, 70)
            .animation(.easeInOut, value: answer.finished)

            // Edu (ouvindo, mais apagado) e o pai
            HStack(alignment: .bottom) {
                PersonagemBolinha(personagem: .edu)
                    .opacity(0.55)
                Spacer()
                PersonagemBolinha(personagem: .pai)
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
