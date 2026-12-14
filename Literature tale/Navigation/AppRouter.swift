import SwiftUI
import Observation

// Todas as cenas da história, em ordem.
// (Não se chama "Scene" porque esse nome já existe no SwiftUI.)
enum StoryScene: Hashable {
    case house          // sala, hoje (Edu e pai)
    case schoolCard     // cartela preta "Colégio São Luzia, 1980"
    case highSchool     // escola + lousa com IA (pai criança)
    case paperCard      // cartela de papel "Tempos atuais" → "Street Rui Monte, 227"
    case actuallyHouse  // quarto colorido, hoje (fim)
}

// Guarda o caminho de telas abertas. É a única fonte de verdade da navegação:
// - ir para a próxima cena = colocar uma cena no fim da lista
// - voltar para a tela inicial = esvaziar a lista
@Observable
final class AppRouter {
    var path: [StoryScene] = []

    func go(to scene: StoryScene) {
        // Evita abrir a mesma cena duas vezes (ex.: dois toques rápidos no botão)
        guard path.last != scene else { return }
        path.append(scene)
    }

    // Volta para a tela inicial, fechando todas as cenas de uma vez
    func backToStart() {
        path.removeAll()
    }
}
