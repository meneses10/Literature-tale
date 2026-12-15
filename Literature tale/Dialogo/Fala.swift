import SwiftUI

enum Lado {
    case esquerda
    case direita
}

// As carinhas do Edu (desenhos em Assets.xcassets)
enum EduExpression: String {
    case bored = "Edu_entendiado"   // começo da história: não quer ler o livro
    case happy = "Edu_feliz"        // fim: a criança foi bem no quiz
    case surprised = "Edu_surpreso" // fim: a criança errou mais do que acertou
}

struct Personagem: Hashable {
    let nome: String
    let cor: Color
    let lado: Lado
    // Desenho do personagem. Sem desenho (nil), aparece a bolinha colorida.
    var image: String? = nil
    // Retrato redondo. Com retrato, o personagem não aparece de corpo inteiro:
    // ele fala por um balão com o retrato ao lado (ex.: o pai nos tempos atuais).
    var portrait: String? = nil
    // true = desenho em preto e branco (o pai jovem, na cena de 1980)
    var blackAndWhite = false

    static let edu = Personagem(nome: "Edu", cor: .yellow, lado: .esquerda, image: EduExpression.bored.rawValue)
    static let pai = Personagem(nome: "Dad", cor: .red, lado: .direita, portrait: "Dad_portrait")
    static let youngDad = Personagem(nome: "YoungDad", cor: .orange, lado: .esquerda,
                                     image: "Pai_preto_branco", blackAndWhite: true)
}

struct Fala: Identifiable {
    let id = UUID()
    let personagem: Personagem
    let texto: String
    // Troca o desenho do personagem a partir desta fala (nil = continua como estava)
    var expression: String? = nil

    static func edu(_ texto: String, expression: EduExpression? = nil) -> Fala {
        Fala(personagem: .edu, texto: texto, expression: expression?.rawValue)
    }
    static func pai(_ texto: String) -> Fala {
        Fala(personagem: .pai, texto: texto)
    }
    static func youngDad(_ texto: String) -> Fala {
        Fala(personagem: .youngDad, texto: texto)
    }
}
