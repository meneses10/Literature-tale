import SwiftUI
 
// Balão com retrato redondo, usado pelo pai nas cenas dos tempos atuais.
// O pai não aparece de corpo inteiro: ele "fala" por este balão,
// com o retrato (moldura roxa e vermelha) ao lado.
 
// Cores da moldura do retrato e do balão (as mesmas do desenho Dad_portrait)
extension Color {
    static let portraitPurple = Color(red: 0x5A / 255, green: 0x2A / 255, blue: 0x8A / 255)
    static let portraitRed = Color(red: 0xE2 / 255, green: 0x48 / 255, blue: 0x3B / 255)
}
 
// O retrato redondo (o desenho já tem a moldura roxa e vermelha)
struct CharacterPortrait: View {
    let image: String
    var size: CGFloat = 150
 
    var body: some View {
        Image(image)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
            // O nome já é lido junto com a fala no balão
            .accessibilityHidden(true)
    }
}
 
// O balão com retrato: nome + conteúdo, botão no canto inferior direito
struct PortraitBalloon<Content: View, NextButton: View>: View {
    let personagem: Personagem
    let portrait: String
    // Largura só do balão (sem o retrato)
    let balloonWidth: CGFloat
    let portraitSize: CGFloat
    // true = balão mais baixo, com o botão no meio do lado direito (cenas atuais)
    let compact: Bool
    let content: Content
    let nextButton: NextButton
 
    init(personagem: Personagem,
         portrait: String,
         balloonWidth: CGFloat = 520,
         portraitSize: CGFloat = 150,
         compact: Bool = false,
         @ViewBuilder content: () -> Content,
         @ViewBuilder nextButton: () -> NextButton) {
        self.personagem = personagem
        self.portrait = portrait
        self.balloonWidth = balloonWidth
        self.portraitSize = portraitSize
        self.compact = compact
        self.content = content()
        self.nextButton = nextButton()
    }
 
    private var onRight: Bool { personagem.lado == .direita }
 
    var body: some View {
        HStack(alignment: .center, spacing: 34) {
            if !onRight {
                CharacterPortrait(image: portrait, size: portraitSize)
            }
 
            VStack(alignment: .leading, spacing: 8) {
                Text(personagem.nome)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.portraitPurple)
 
                content
            }
            // VoiceOver lê "Nome, texto" como um elemento só
            .accessibilityElement(children: .combine)
            .padding(.leading, 32)
            // Espaço para o botão: no canto de baixo, ou no meio da direita (compacto)
            .padding(.trailing, compact ? 88 : 32)
            .padding(.top, compact ? 22 : 26)
            .padding(.bottom, compact ? 22 : 56)
            .frame(width: balloonWidth, alignment: .leading)
            .background {
                FramedBalloonBackground(pointsRight: onRight)
            }
            .overlay(alignment: compact ? .trailing : .bottomTrailing) {
                nextButton
                    .padding(16)
            }
 
            if onRight {
                CharacterPortrait(image: portrait, size: portraitSize)
            }
        }
    }
}
 
// Fundo do balão: branco, borda roxa por fora e vermelha por dentro
// (igual à moldura do retrato) e um rabinho apontando para o retrato.
struct FramedBalloonBackground: View {
    let pointsRight: Bool
 
    var body: some View {
        ZStack(alignment: pointsRight ? .trailing : .leading) {
            // Rabinho: fica atrás do balão e sai pela lateral
            BalloonSideTail()
                .fill(Color.portraitPurple)
                .frame(width: 34, height: 44)
                .scaleEffect(x: pointsRight ? 1 : -1)
                .offset(x: pointsRight ? 28 : -28)
 
            RoundedRectangle(cornerRadius: 28)
                .fill(.white)
            RoundedRectangle(cornerRadius: 28)
                .strokeBorder(Color.portraitPurple, lineWidth: 8)
            RoundedRectangle(cornerRadius: 21)
                .strokeBorder(Color.portraitRed, lineWidth: 4)
                .padding(7)
        }
        .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
    }
}
 
// Triângulo apontando para a direita (espelhado quando o retrato está na esquerda)
struct BalloonSideTail: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
 
#Preview(traits: .landscapeRight) {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        PortraitBalloon(personagem: .pai, portrait: "Dad_portrait") {
            Text("That's a waste of time...")
                .font(.system(size: 26))
                .foregroundStyle(.black)
        } nextButton: {
            Image(systemName: "chevron.right")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(Color.portraitPurple, in: Circle())
        }
    }
}
 
