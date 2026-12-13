import SwiftUI

enum Lado {
    case esquerda
    case direita
}

struct Personagem: Hashable {
    let nome: String
    let cor: Color
    let lado: Lado

    static let edu = Personagem(nome: "Edu", cor: .yellow, lado: .esquerda)
    static let pai = Personagem(nome: "Dad", cor: .red, lado: .direita)
    static let youngDad = Personagem(nome: "YoungDad", cor: .orange, lado: .esquerda)
}
struct Fala: Identifiable {
    let id = UUID()
    let personagem: Personagem
    let texto: String

    static func edu(_ texto: String) -> Fala {
        Fala(personagem: .edu, texto: texto)
    }

    static func pai(_ texto: String) -> Fala {
        Fala(personagem: .pai, texto: texto)
    }
    static func younDad(_ texto: String) -> Fala {
        Fala(personagem: .youngDad, texto: texto)
    }
}
