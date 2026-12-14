import SwiftUI

// O quiz na lousa, logo depois da explicação do livro.
// 3 perguntas (da IA ou do quiz fixo), uma por vez.
// Quem guarda as perguntas e os acertos é o QuizViewModel; esta tela só mostra.
struct Quiz_view: View {
    let livro: Livro
    let quiz: QuizViewModel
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

                VStack(spacing: altura * 0.025) {
                    if quiz.isLoading {
                        ProgressView("The teacher is preparing a quiz...")
                            .tint(.black)
                            .font(.custom("ChalkboardSE-Regular", size: largura * 0.02, relativeTo: .body))
                    } else if let pergunta = quiz.currentQuestion {
                        Text("Question \(quiz.currentIndex + 1) of \(quiz.questions.count)")
                            .font(.custom("ChalkboardSE-Regular", size: largura * 0.018, relativeTo: .subheadline))

                        Text(pergunta.question)
                            .font(.custom("ChalkboardSE-Bold", size: largura * 0.03, relativeTo: .title))
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)
                            .accessibilityAddTraits(.isHeader)

                        // As 3 opções
                        VStack(spacing: 14) {
                            ForEach(pergunta.options.indices, id: \.self) { indice in
                                botaoDeOpcao(pergunta, indice: indice, largura: largura)
                            }
                        }

                        if quiz.hasAnswered {
                            feedback(pergunta, largura: largura)
                                .transition(.opacity)
                        }
                    }
                }
                .foregroundStyle(.black)
                .frame(width: largura * 0.72, height: altura * 0.75)
                .position(x: largura * 0.5, y: altura * 0.5)
                .animation(.easeInOut, value: quiz.hasAnswered)
                .animation(.easeInOut, value: quiz.currentIndex)
                .animation(.easeInOut, value: quiz.isLoading)
            }
        }
        .ignoresSafeArea()
        // Garante o quiz mesmo se esta tela abrir antes da explicação terminar
        .onAppear { quiz.prepare(livro) }
    }

    // Um botão de resposta. Depois de responder: verde = certa, vermelho = a escolhida errada.
    private func botaoDeOpcao(_ pergunta: QuizQuestion, indice: Int, largura: CGFloat) -> some View {
        let ehCerta = indice == pergunta.correctIndex
        let foiEscolhida = indice == quiz.selectedIndex

        var fundo: Color = .white.opacity(0.85)
        if quiz.hasAnswered && ehCerta {
            fundo = .green.opacity(0.75)
        } else if foiEscolhida {
            fundo = .red.opacity(0.7)
        }

        return Button {
            quiz.choose(indice)
            // VoiceOver: avisa se acertou
            let aviso = quiz.answeredCorrectly
                ? "Correct!"
                : "Not quite. The answer is \(pergunta.correctAnswer)."
            AccessibilityNotification.Announcement(aviso).post()
        } label: {
            Text(pergunta.options[indice])
                .font(.custom("ChalkboardSE-Regular", size: largura * 0.021, relativeTo: .body))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .frame(maxWidth: largura * 0.55)
                .background(fundo, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(.black.opacity(0.4), lineWidth: 2))
        }
        .disabled(quiz.hasAnswered)
        .accessibilityAddTraits(foiEscolhida ? .isSelected : [])
    }

    // "Muito bem!" ou a resposta certa, + botão Next / Continue
    private func feedback(_ pergunta: QuizQuestion, largura: CGFloat) -> some View {
        VStack(spacing: 12) {
            Text(quiz.answeredCorrectly ? "Great job!" : "Not quite! The answer is: \(pergunta.correctAnswer)")
                .font(.custom("ChalkboardSE-Bold", size: largura * 0.021, relativeTo: .body))
                .multilineTextAlignment(.center)

            if quiz.isLastQuestion {
                Text("You got \(quiz.score) of \(quiz.questions.count) right!")
                    .font(.custom("ChalkboardSE-Regular", size: largura * 0.02, relativeTo: .body))
            }

            Button {
                if quiz.isLastQuestion {
                    aoTerminar()
                } else {
                    quiz.next()
                    if let nova = quiz.currentQuestion {
                        AccessibilityNotification.Announcement(nova.question).post()
                    }
                }
            } label: {
                Text(quiz.isLastQuestion ? "Continue" : "Next")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 220, height: 60)
                    .background(Color.corFonteInicio, in: Capsule())
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            }
            .accessibilityHint(quiz.isLastQuestion ? "Goes back to the conversation" : "Shows the next question")
        }
    }
}

#Preview(traits: .landscapeRight) {
    Quiz_view(livro: .Cortico, quiz: QuizViewModel()) {
        print("Fim do quiz")
    }
}
