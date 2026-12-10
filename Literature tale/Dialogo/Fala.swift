import SwiftUI

// De que lado da tela o personagem fica
enum Lado {
    case esquerda
    case direita
}

// Um personagem da história: nome, cor da bolinha e lado da tela.
// Para criar um personagem novo, copie uma das linhas `static let` lá embaixo.
struct Personagem: Hashable {
    let nome: String
    let cor: Color
    let lado: Lado

    static let edu = Personagem(nome: "Edu", cor: .yellow, lado: .esquerda)
    static let pai = Personagem(nome: "Dad", cor: .red, lado: .direita)
}

// Uma fala: quem fala + o texto.
// Atalhos: Fala.edu("...") e Fala.pai("...")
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
}
