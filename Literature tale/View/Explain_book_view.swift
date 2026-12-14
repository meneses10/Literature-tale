import SwiftUI

// A lousa em tela cheia, depois do zoom.
// Mostra o título do livro e a explicação aparecendo aos poucos (vinda da NarradorIA).
// Quando a explicação termina, aparece o botão "Continue", que chama `aoTerminar`.
struct ExplainBook: View {
    let livro: Livro
    let narrator: Narrator
    let aoTerminar: () -> Void

    // Palavras difíceis: a criança toca e aparece uma explicação curta
    @State private var words = HardWordViewModel()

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

                    if narrator.finished && !livro.hardWords.isEmpty {
                        palavrasDificeis(largura: largura)
                            .transition(.opacity)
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
   
        .onAppear { narrator.prepare(livro) }
        
        // Com VoiceOver, lê a explicação inteira quando ela fica pronta
        .onChange(of: narrator.finished) { _, terminou in
            if terminou {
                AccessibilityNotification.Announcement(narrator.text).post()
            }
        }
    }
}

extension ExplainBook {
    // Os botões das palavras + o cartão com o significado da palavra tocada
    private func palavrasDificeis(largura: CGFloat) -> some View {
        VStack(spacing: 12) {
            Text("Tap a word to learn what it means:")
                .font(.custom("ChalkboardSE-Regular", size: largura * 0.016, relativeTo: .subheadline))

            HStack(spacing: 12) {
                ForEach(livro.hardWords) { palavra in
                    let escolhida = words.selected == palavra
                    Button {
                        words.explain(palavra, in: livro)
                    } label: {
                        Text(palavra.word)
                            .font(.custom("ChalkboardSE-Bold", size: largura * 0.017, relativeTo: .body))
                            .foregroundStyle(escolhida ? Color.white : Color.black)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 8)
                            .background(escolhida ? Color.corFonteInicio : Color.white.opacity(0.85), in: Capsule())
                            .overlay(Capsule().stroke(.black.opacity(0.4), lineWidth: 2))
                    }
                    .accessibilityHint("Explains what this word means")
                    .accessibilityAddTraits(escolhida ? .isSelected : [])
                }
            }

            if let palavra = words.selected {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(palavra.word)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.corFonteInicio)
                        if words.meaning.isEmpty {
                            ProgressView()
                                .tint(.black)
                        } else {
                            Text(words.meaning)
                                .font(.system(size: 20))
                                .foregroundStyle(.black)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityElement(children: .combine)

                    Spacer(minLength: 0)

                    Button {
                        words.close()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.corFonteInicio, in: Circle())
                    }
                    .accessibilityLabel("Close")
                }
                .padding(16)
                .frame(width: largura * 0.5)
                .background(.white, in: RoundedRectangle(cornerRadius: 18))
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: words.selected)
        // VoiceOver lê o significado quando ele fica pronto
        .onChange(of: words.finished) { _, terminou in
            if terminou, let palavra = words.selected {
                AccessibilityNotification.Announcement("\(palavra.word): \(words.meaning)").post()
            }
        }
    }
}

#Preview(traits: .landscapeRight) {
    ExplainBook(livro: .Cortico, narrator: Narrator()) {
        print("Voltar para o diálogo")
    }
}
