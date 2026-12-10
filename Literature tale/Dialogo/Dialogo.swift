import SwiftUI

// Diálogo reutilizável: personagem + balão de fala + botão de avançar no canto do balão.
// Ao tocar no botão, passa para a próxima fala. Depois da última, chama `aoTerminar`
// (é ali que você muda de cena).
//
// Uso em qualquer tela:
//     Dialogo(falas: minhasFalas) {
//         irParaProximaCena = true
//     }
//     .position(x: largura * 0.3, y: altura * 0.75)
struct Dialogo: View {
    let falas: [Fala]
    var corPersonagem: Color = .yellow
    let aoTerminar: () -> Void

    @State private var indice = 0
    @State private var pulando = false
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    private var ehUltima: Bool { indice >= falas.count - 1 }

    var body: some View {
        if falas.isEmpty {
            EmptyView()
        } else {
            HStack(alignment: .bottom, spacing: 0) {
                PersonagemBolinha(cor: corPersonagem)
                    // Pulinho quando troca de fala (desligado com Reduce Motion)
                    .offset(y: pulando ? -14 : 0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.5), value: pulando)

                BalaoDeFala(fala: falas[indice], ehUltima: ehUltima, avancar: avancar)
                    .padding(.bottom, 70)
            }
            // Toque mágico do VoiceOver (dois dedos, dois toques) também avança
            .accessibilityAction(.magicTap) { avancar() }
        }
    }

    private func avancar() {
        guard !ehUltima else {
            aoTerminar()
            return
        }

        withAnimation(.easeInOut(duration: 0.25)) {
            indice += 1
        }

        // O foco do VoiceOver fica no botão, então anunciamos a fala nova
        let nova = falas[indice]
        AccessibilityNotification.Announcement("\(nova.personagem): \(nova.texto)").post()

        if !reduzirMovimento {
            pulando = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                pulando = false
            }
        }
    }
}

// O personagem de exemplo: uma bolinha amarela. Troque por uma Image depois.
struct PersonagemBolinha: View {
    var cor: Color = .yellow

    var body: some View {
        Circle()
            .fill(cor)
            .overlay(Circle().stroke(.black.opacity(0.25), lineWidth: 3))
            .frame(width: 110, height: 110)
            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            .accessibilityHidden(true)
    }
}

// O balão: nome + texto, rabinho apontando para o personagem, botão no canto inferior direito.
struct BalaoDeFala: View {
    let fala: Fala
    let ehUltima: Bool
    let avancar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(fala.personagem)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.corFonteInicio)

            Text(fala.texto)
                .font(.system(size: 26))
                .foregroundStyle(.black)
                .fixedSize(horizontal: false, vertical: true)
                .id(fala.id)
                .transition(.opacity)
        }
        // VoiceOver lê "Nome, texto" como um elemento só
        .accessibilityElement(children: .combine)
        .padding(.horizontal, 28)
        .padding(.top, 22)
        .padding(.bottom, 52) // espaço para o botão no canto
        .frame(width: 520, alignment: .leading)
        .background(alignment: .bottomLeading) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 28)
                    .fill(.white)
                RabinhoDoBalao()
                    .fill(.white)
                    .frame(width: 40, height: 34)
                    .offset(x: -22, y: 10)
            }
            .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
        }
        .overlay(alignment: .bottomTrailing) {
            Button(action: avancar) {
                Image(systemName: ehUltima ? "checkmark" : "chevron.right")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(Color.corFonteInicio, in: Circle())
            }
            .padding(12)
            .accessibilityLabel(ehUltima ? "Continue" : "Next line")
            .accessibilityHint(ehUltima ? "Goes to the next scene" : "Shows what the character says next")
        }
    }
}

// Triângulo do balão apontando para baixo/esquerda (para o personagem)
struct RabinhoDoBalao: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX * 0.55, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

#Preview(traits: .landscapeRight) {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        Dialogo(falas: [
            Fala(personagem: "Sunny", texto: "Hi! Welcome to my house."),
            Fala(personagem: "Sunny", texto: "Tap the arrow to keep talking with me.")
        ]) {
            print("Fim do diálogo")
        }
    }
}
