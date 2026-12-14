//Todas as informações dos livros irão ficar aqui nessa parte.
import Foundation

// Uma palavra difícil que aparece na lousa.
// `fallbackMeaning` é usado quando a IA não está disponível ou demora demais
// e também vai no pedido como fato, para a IA não inventar.
struct HardWord: Identifiable, Hashable {
    let word: String
    let fallbackMeaning: String
    var id: String { word }
}

struct Livro {
    let title: String
    let author: String
    // Texto usado quando a IA não está disponível E como fatos que a IA pode usar
    let Text_tratamento_erro: String
    // Quiz fixo, usado quando a IA não está disponível ou demora demais
    let fallbackQuiz: [QuizQuestion]
    // Palavras que a criança pode tocar na lousa para ver o significado
    let hardWords: [HardWord]
    // Fatos curtos e CERTOS sobre o livro (nomes, lugares, quem é quem).
    // Vão em todos os pedidos para a IA, para ela não inventar,
    // e servem para conferir as respostas do quiz.
    let keyFacts: [String]

    // Todos os fatos juntos, prontos para ir no pedido da IA
    var factsText: String {
        ([Text_tratamento_erro] + keyFacts.map { "- \($0)" }).joined(separator: "\n")
    }

    //Livro do pai
    static let Cortico = Livro(
        title: "O Cortiço",
        author: "Aluísio Azevedo",
        Text_tratamento_erro: """
            O Cortiço is a Brazilian novel written by Aluísio Azevedo in 1890. \
            It shows the busy life of many poor families living together in a crowded tenement in Rio de Janeiro, \
            and João Romão, the owner of the cortiço, the tavern and the stone quarry, who only cares about getting rich. \
            The book helps us see how the place where people live can shape their lives.
            """,
        fallbackQuiz: [
            QuizQuestion(question: "Where does O Cortiço take place?",
                         options: ["Rio de Janeiro", "São Paulo", "Salvador"],
                         correctIndex: 0),
            QuizQuestion(question: "Who is the owner of the cortiço?",
                         options: ["João Romão", "Simão Bacamarte", "Bento"],
                         correctIndex: 0),
            QuizQuestion(question: "What is a cortiço?",
                         options: ["A crowded place where many poor families live together",
                                   "A big farm in the countryside",
                                   "A school for rich children"],
                         correctIndex: 0)
        ],
        hardWords: [
            HardWord(word: "Cortiço",
                     fallbackMeaning: "A big old building where many poor families rent small rooms and share almost everything."),
            HardWord(word: "Tenement",
                     fallbackMeaning: "The English word for cortiço: a crowded building where many families live close together."),
            HardWord(word: "Novel",
                     fallbackMeaning: "A long story written in a book, with many characters and events."),
            HardWord(word: "Owner",
                     fallbackMeaning: "The person who a place belongs to. In the book, João Romão owns the cortiço.")
        ],
        keyFacts: [
            "The book was written by Aluísio Azevedo and published in 1890.",
            "The story takes place in Rio de Janeiro, in the 1800s.",
            "João Romão is the owner of the cortiço, the tavern and the stone quarry. He is a Portuguese immigrant who only cares about getting rich.",
            "To get rich, João Romão pays his workers very little and even takes things that are not his.",
            "The cortiço is called São Romão, after its owner, João Romão.",
            "Bertoleza lives with João Romão and helps him from Sunday to Sunday, working without rest.",
            "Miranda is a rich Portuguese merchant who lives in a big house next to the cortiço.",
            "Miranda and João Romão are rivals: they argue over a small strip of land that Miranda wants to buy to make his backyard bigger.",
            "Rita Baiana is a cheerful woman from the cortiço who loves music and dancing.",
            "Jerônimo is a Portuguese worker who moves into the cortiço and slowly changes his ways.",
            "A cortiço is a crowded building where many poor families rent small rooms and share almost everything.",
            "The book shows how the place where people live can shape their lives."
        ]
    )

    //Livro da mãe
    static let Alienista = Livro(
        title: "O Alienista",
        author: "Machado de Assis",
        Text_tratamento_erro: """
            O Alienista is a Brazilian story written by Machado de Assis in 1882. \
            Doctor Simão Bacamarte opens a house for "crazy" people in the small town of Itaguaí \
            and starts deciding that more and more people are not normal. \
            The story makes us think: who decides what is normal?
            """,
        fallbackQuiz: [
            QuizQuestion(question: "Who is the main character of O Alienista?",
                         options: ["Doctor Simão Bacamarte", "João Romão", "Capitu"],
                         correctIndex: 0),
            QuizQuestion(question: "In which town does the story happen?",
                         options: ["Itaguaí", "Rio de Janeiro", "Recife"],
                         correctIndex: 0),
            QuizQuestion(question: "What does the story make us think about?",
                         options: ["Who decides what is normal",
                                   "How to win a football game",
                                   "How to cook a cake"],
                         correctIndex: 0)
        ],
        hardWords: [
            HardWord(word: "Alienista",
                     fallbackMeaning: "An old word for a doctor who takes care of people's minds."),
            HardWord(word: "Normal",
                     fallbackMeaning: "What most people think is usual or expected. The story asks who gets to decide that.")
        ],
        keyFacts: [
            "The story was written by Machado de Assis and published in 1882.",
            "Doctor Simão Bacamarte is the main character.",
            "The story takes place in the small town of Itaguaí.",
            "Simão Bacamarte opens a house for people he thinks are not normal, called the Casa Verde (Green House).",
            "The story makes us think about who decides what is normal."
        ]
    )
}
