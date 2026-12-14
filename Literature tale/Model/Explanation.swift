//Todas as informações dos livros irão ficar aqui nessa parte.
import Foundation

struct Livro {
    let title: String
    let author: String
    let Text_tratamento_erro: String

    //Livro do pai
    static let Cortico = Livro(
        title: "O Cortiço",
        author: "Aluísio Azevedo",
        Text_tratamento_erro: """
            O Cortiço is a Brazilian novel written by Aluísio Azevedo in 1890. \
            It shows the busy life of many poor families living together in a crowded tenement in Rio de Janeiro, \
            and João Romão, its owner, who only cares about getting rich. \
            The book helps us see how the place where people live can shape their lives.
            """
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
            """
    )
}
