import SwiftUI
 
// Posições das cenas dos tempos atuais, medidas no Figma "Casa moderna".
// Tudo em fração da tela (0.5 = metade da largura ou da altura).
enum PresentDayLayout {
    // Altura do corpo do Edu (ele encosta na borda de baixo)
    static let characterHeight: CGFloat = 0.54
    // Distância do Edu até a borda esquerda
    static let sideMargin: CGFloat = 0.075
    // Retângulo onde fica o balão do Edu (x, y do canto de cima à esquerda, largura, altura)
    static let balloonArea = CGRect(x: 0.231, y: 0.314, width: 0.584, height: 0.125)
    // O balão do pai (com o retrato) fica embaixo, à direita, a esta distância da borda de baixo
    static let portraitBalloonBottom: CGFloat = 40
    // Na escola (1980) o balão fica mais embaixo, ao lado do pai jovem, para não cobrir a lousa
    static let schoolBalloonArea = CGRect(x: 0.30, y: 0.60, width: 0.50, height: 0.125)
}

// Onde o corpo está dentro de cada desenho (os SVGs têm espaço vazio em volta).
// canvas = tamanho do SVG; body = do topo do cabelo até a faixa da cintura.
// O que fica abaixo da cintura (as mãos) sai para fora da tela, como no Figma.
struct DrawingBody {
    let canvas: CGSize
    let body: CGRect

    // Edu (todas as expressões): SVG de 980 x 980
    static let edu = DrawingBody(canvas: CGSize(width: 980, height: 980),
                                 body: CGRect(x: 335, y: 142, width: 465, height: 515))
    // Pai jovem (Pai_preto_branco): SVG de 366 x 579
    static let youngDad = DrawingBody(canvas: CGSize(width: 366, height: 579),
                                      body: CGRect(x: 32, y: 0, width: 299, height: 514))

    static func of(image: String) -> DrawingBody {
        image == "Pai_preto_branco" ? .youngDad : .edu
    }
}
 
struct Dialogo: View {
    let falas: [Fala]
    // true = layout das cenas atuais (Edu grande embaixo e balão no retângulo do Figma).
    // O Dialogo precisa ocupar a tela inteira: .frame(width: largura, height: altura).
    // false = layout de sempre (personagens pequenos, balão em cima deles), usado em 1980.
    var presentDayLayout = false
    // Onde fica o balão no layout grande (a cena da escola usa PresentDayLayout.schoolBalloonArea)
    var balloonArea: CGRect = PresentDayLayout.balloonArea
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
        } else if presentDayLayout {
            presentDayBody
        } else {
            classicBody
        }
    }
 
    // Cenas atuais: o Edu grande embaixo à esquerda, o balão do Edu no retângulo
    // do Figma (no alto) e o balão do pai, com o retrato, embaixo à direita.
    private var presentDayBody: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let area = balloonArea
            let falaAtual = falas[indice]
 
            ZStack(alignment: .topLeading) {
                // Personagens de corpo inteiro, encostados embaixo
                HStack(alignment: .bottom) {
                    ForEach(personagensDeCorpoInteiro.filter { $0.lado == .esquerda }, id: \.self) { p in
                        bolinha(p, falando: p == falaAtual.personagem,
                                height: height * PresentDayLayout.characterHeight)
                    }
                    Spacer()
                    ForEach(personagensDeCorpoInteiro.filter { $0.lado == .direita }, id: \.self) { p in
                        bolinha(p, falando: p == falaAtual.personagem,
                                height: height * PresentDayLayout.characterHeight)
                    }
                }
                .padding(.horizontal, width * PresentDayLayout.sideMargin)
                .frame(width: width, height: height, alignment: .bottom)
 
                if falaAtual.personagem.portrait != nil {
                    // Balão do pai com o retrato: embaixo, à direita
                    BalaoDeFala(fala: falaAtual, ehUltima: ehUltima, avancar: avancar)
                        .padding(.trailing, width * PresentDayLayout.sideMargin)
                        .padding(.bottom, PresentDayLayout.portraitBalloonBottom)
                        .frame(width: width, height: height, alignment: .bottomTrailing)
                } else {
                    // Balão do Edu: no retângulo do Figma
                    BalaoDeFala(fala: falaAtual, ehUltima: ehUltima, avancar: avancar,
                                width: width * area.width, compact: true)
                        .offset(x: width * area.minX, y: height * area.minY)
                }
            }
        }
        // Toque mágico do VoiceOver (dois dedos, dois toques) também avança
        .accessibilityAction(.magicTap) { avancar() }
    }
 
    // Layout de sempre (cena de 1980): personagens pequenos e o balão em cima deles
    private var classicBody: some View {
        let falaAtual = falas[indice]
        let naEsquerda = falaAtual.personagem.lado == .esquerda
 
        return VStack(alignment: naEsquerda ? .leading : .trailing, spacing: 18) {
            BalaoDeFala(fala: falaAtual, ehUltima: ehUltima, avancar: avancar)
                // Afasta o balão da borda para o rabinho apontar para a bolinha
                .padding(naEsquerda ? Edge.Set.leading : Edge.Set.trailing,
                         falaAtual.personagem.portrait == nil ? 70 : 0)
 
            HStack(alignment: .bottom) {
                // Personagens da esquerda
                ForEach(personagensDeCorpoInteiro.filter { $0.lado == .esquerda }, id: \.self) { p in
                    bolinha(p, falando: p == falaAtual.personagem)
                }
                Spacer()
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
 
    // O desenho atual de um personagem: a última expressão que ele usou
    // até a fala atual, ou o desenho padrão dele.
    private func imagem(de p: Personagem) -> String? {
        let ateAgora = falas[0...indice]
        let ultimaExpressao = ateAgora.last { $0.personagem == p && $0.expression != nil }
        return ultimaExpressao?.expression ?? p.image
    }
 
    // height: altura do corpo (Edu grande). nil = tamanho pequeno de sempre.
    private func bolinha(_ p: Personagem, falando: Bool, height: CGFloat? = nil) -> some View {
        PersonagemBolinha(personagem: p, image: imagem(de: p), height: height)
            // Quem não está falando fica mais apagado
            .opacity(falando ? 1 : 0.55)
            // Pulinho de quem fala (desligado com Reduce Motion).
            // O Edu grande não pula: ele é cortado pela borda da tela.
            .offset(y: falando && pulando && height == nil ? -16 : 0)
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
    // Altura do corpo do personagem na tela. nil = tamanho pequeno (190) com o nome embaixo.
    var height: CGFloat? = nil
 
    var body: some View {
        if let height, let desenho = image ?? personagem.image {
            // Personagem grande (como no Figma): o desenho fica com a altura pedida
            // e as margens vazias do SVG são descontadas, para o corpo encostar
            // na borda de baixo da tela.
            let box = DrawingBody.of(image: desenho)
            let scale = height / box.body.height
            Image(desenho)
                .resizable()
                .scaledToFit()
                .frame(width: box.canvas.width * scale, height: box.canvas.height * scale)
                // Desconta as margens vazias do SVG: o corpo encosta nas bordas
                .padding(.top, -box.body.minY * scale)
                .padding(.bottom, -(box.canvas.height - box.body.maxY) * scale)
                .padding(.leading, -box.body.minX * scale)
                .padding(.trailing, -(box.canvas.width - box.body.maxX) * scale)
                .grayscale(personagem.blackAndWhite ? 1 : 0)
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                .accessibilityHidden(true)
        } else {
            smallCharacter
        }
    }
 
    // Tamanho pequeno de sempre: desenho (ou bolinha) com o nome embaixo
    private var smallCharacter: some View {
        VStack(spacing: 6) {
            if let desenho = image ?? personagem.image {
                // Personagem com desenho (ex.: Edu)
                Image(desenho)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 190, height: 190)
                    .grayscale(personagem.blackAndWhite ? 1 : 0)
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
    // Largura total do balão (com o retrato, quando tiver)
    var width: CGFloat = 520
    // true = balão mais baixo, com o botão no meio do lado direito (cenas atuais)
    var compact = false
 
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
 
    private var balaoSimples: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(fala.personagem.nome)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.corFonteInicio)
 
            textoDaFala
        }
        // VoiceOver lê "Nome, texto" como um elemento só
        .accessibilityElement(children: .combine)
        .padding(.leading, 28)
        // Espaço para o botão: no canto de baixo, ou no meio da direita (compacto)
        .padding(.trailing, compact ? 84 : 28)
        .padding(.top, compact ? 18 : 22)
        .padding(.bottom, compact ? 18 : 52)
        .frame(width: width, alignment: .leading)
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
        .overlay(alignment: compact ? .trailing : .bottomTrailing) {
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
 
