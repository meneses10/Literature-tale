import SwiftUI
 
 
struct Dialogo: View {
    let falas: [Fala]
    let aoTerminar: () -> Void
 
    @State private var indice = 0
    @State private var pulando = false
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
 
    private var ehUltima: Bool { indice >= falas.count - 1 }
 
    // Todos os personagens que aparecem nas falas, sem repetir, na ordem em que aparecem
    private var personagens: [Personagem] {
        var lista: [Personagem] = []
        for fala in falas where !lista.contains(fala.personagem) {
            lista.append(fala.personagem)
        }
        return lista
    }
 
    // Quem aparece embaixo do balão. Personagens com retrato (ex.: o pai)
    // ficam de fora: eles aparecem só no balão, com o retrato ao lado.
    private var personagensDeCorpoInteiro: [Personagem] {
        personagens.filter { $0.portrait == nil }
    }
 
    var body: some View {
        if falas.isEmpty {
            EmptyView()
        } else {
            let falaAtual = falas[indice]
            let naEsquerda = falaAtual.personagem.lado == .esquerda
 
            // Quem tem retrato (o pai) fala na mesma fileira do Edu, na altura dele.
            // Os outros falam num balão em cima da fileira.
            let comRetrato = falaAtual.personagem.portrait != nil
 
            VStack(alignment: naEsquerda ? .leading : .trailing, spacing: 18) {
                if !comRetrato {
                    BalaoDeFala(fala: falaAtual, ehUltima: ehUltima, avancar: avancar)
                        // Afasta o balão da borda para o rabinho apontar para a bolinha
                        .padding(naEsquerda ? Edge.Set.leading : Edge.Set.trailing, 70)
                }
 
                HStack(alignment: .bottom) {
                    // Personagens da esquerda
                    ForEach(personagensDeCorpoInteiro.filter { $0.lado == .esquerda }, id: \.self) { p in
                        bolinha(p, falando: p == falaAtual.personagem)
                    }
                    // Balão com retrato de quem fala na esquerda
                    if comRetrato && naEsquerda {
                        BalaoDeFala(fala: falaAtual, ehUltima: ehUltima, avancar: avancar)
                    }
                    Spacer()
                    // Balão com retrato de quem fala na direita (o pai)
                    if comRetrato && !naEsquerda {
                        BalaoDeFala(fala: falaAtual, ehUltima: ehUltima, avancar: avancar)
                    }
                    // Personagens da direita
                    ForEach(personagensDeCorpoInteiro.filter { $0.lado == .direita }, id: \.self) { p in
                        bolinha(p, falando: p == falaAtual.personagem)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: naEsquerda ? .leading : .trailing)
            // Toque mágico do VoiceOver (dois dedos, dois toques) também avança
            .accessibilityAction(.magicTap) { avancar() }
        }
    }
 
    // O desenho atual de um personagem: a última expressão que ele usou
    // até a fala atual, ou o desenho padrão dele.
    private func imagem(de p: Personagem) -> String? {
        let ateAgora = falas[0...indice]
        let ultimaExpressao = ateAgora.last { $0.personagem == p && $0.expression != nil }
        return ultimaExpressao?.expression ?? p.image
    }
 
    private func bolinha(_ p: Personagem, falando: Bool) -> some View {
        PersonagemBolinha(personagem: p, image: imagem(de: p))
            // Quem não está falando fica mais apagado
            .opacity(falando ? 1 : 0.55)
            // Pulinho de quem fala (desligado com Reduce Motion)
            .offset(y: falando && pulando ? -16 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.5), value: pulando)
    }
 
    private func avancar() {
        guard !ehUltima else {
            aoTerminar()
            return
        }
 
        // Com Reduce Motion, o balão troca de lado sem deslizar
        if reduzirMovimento {
            indice += 1
        } else {
            withAnimation(.easeInOut(duration: 0.3)) {
                indice += 1
            }
        }
 
        // O foco do VoiceOver fica no botão, então anunciamos a fala nova
        let nova = falas[indice]
        AccessibilityNotification.Announcement("\(nova.personagem.nome): \(nova.texto)").post()
 
        if !reduzirMovimento {
            pulando = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                pulando = false
            }
        }
    }
}
 
struct PersonagemBolinha: View {
    let personagem: Personagem
    // Desenho a mostrar (ex.: Edu feliz). Se for nil, usa o do personagem.
    var image: String? = nil
 
    var body: some View {
        VStack(spacing: 6) {
            if let desenho = image ?? personagem.image {
                // Personagem com desenho (ex.: Edu)
                Image(desenho)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 190, height: 190)
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            } else {
                // Personagem ainda sem desenho: bolinha colorida
                Circle()
                    .fill(personagem.cor)
                    .overlay(Circle().stroke(.black.opacity(0.25), lineWidth: 3))
                    .frame(width: 110, height: 110)
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            }
 
            Text(personagem.nome)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(.black.opacity(0.45), in: Capsule())
        }
        // O nome já é lido junto com a fala no balão
        .accessibilityHidden(true)
    }
}
 
// O balão: nome + texto, rabinho apontando para quem fala, botão no canto inferior direito.
struct BalaoDeFala: View {
    let fala: Fala
    let ehUltima: Bool
    let avancar: () -> Void
 
    private var naEsquerda: Bool { fala.personagem.lado == .esquerda }
 
    var body: some View {
        if let portrait = fala.personagem.portrait {
            // Balão com retrato (o pai nos tempos atuais)
            PortraitBalloon(personagem: fala.personagem, portrait: portrait) {
                textoDaFala
            } nextButton: {
                botaoAvancar(cor: .portraitPurple)
            }
        } else {
            balaoSimples
        }
    }
 
    private var textoDaFala: some View {
        Text(fala.texto)
            .font(.system(size: 26))
            .foregroundStyle(.black)
            .fixedSize(horizontal: false, vertical: true)
            .id(fala.id)
            .transition(.opacity)
    }
 
    private func botaoAvancar(cor: Color) -> some View {
        Button(action: avancar) {
            Image(systemName: ehUltima ? "checkmark" : "chevron.right")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(cor, in: Circle())
        }
        .accessibilityLabel(ehUltima ? "Continue" : "Next line")
        .accessibilityHint(ehUltima ? "Goes to the next scene" : "Shows the next line of the conversation")
    }
 
    // Balão branco com o personagem de corpo inteiro embaixo (Edu, pai jovem)
    private var balaoSimples: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(fala.personagem.nome)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.corFonteInicio)
 
            textoDaFala
        }
        // VoiceOver lê "Nome, texto" como um elemento só
        .accessibilityElement(children: .combine)
        .padding(.horizontal, 28)
        .padding(.top, 22)
        .padding(.bottom, 52) // espaço para o botão no canto
        .frame(width: 520, alignment: .leading)
        .background {
            ZStack(alignment: naEsquerda ? .bottomLeading : .bottomTrailing) {
                RoundedRectangle(cornerRadius: 28)
                    .fill(.white)
                RabinhoDoBalao()
                    .fill(.white)
                    .frame(width: 40, height: 34)
                    // Espelha o rabinho quando quem fala está na direita
                    .scaleEffect(x: naEsquerda ? 1 : -1)
                    .offset(x: naEsquerda ? -22 : 22, y: 10)
            }
            .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
        }
        .overlay(alignment: .bottomTrailing) {
            botaoAvancar(cor: .corFonteInicio)
                .padding(12)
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
            .edu("I still don't believe my teacher gave me this book."),
            .pai("That's a waste of time...")
        ]) {
            print("Fim do diálogo")
        }
        .frame(width: 1000)
    }
}
 
