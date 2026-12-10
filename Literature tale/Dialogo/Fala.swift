import Foundation

// Uma fala de um personagem.
// Para criar um diálogo, faça uma lista: [Fala(personagem: "...", texto: "..."), ...]
struct Fala: Identifiable, Hashable {
    let id = UUID()
    let personagem: String
    let texto: String
}
