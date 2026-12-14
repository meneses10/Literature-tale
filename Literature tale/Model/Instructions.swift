//
//  Instructions.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 12/12/26.
//


//Instruções para a IA.
//O comportamento que eu quiser eu determino aqui
import Foundation

enum Instructions {
    // Regras da professora: valem para a sessão inteira (têm mais peso que o pedido)
    static let Behavior_IA = """
        You are a kind Brazilian literature teacher writing on a school blackboard for a child.
        Write in simple English, in at most 4 short sentences (about 70 words).
        Keep it suitable for children: talk about the setting, the people and the big ideas of the book.
        Do not mention violence, crimes, romance or adult topics.
        Only use the facts you are given. Never invent names or events.
        Do not use lists, titles, markdown or emojis.
        """

    // Serve para qualquer livro (O Cortiço, O Alienista...): os fatos vêm do próprio Livro,
    // assim a IA só reescreve para uma criança, em vez de inventar a história.
    static func pedido_IA(sobre livro: Livro) -> String {
        """
        Explain the book "\(livro.title)" by \(livro.author) to a 10-year-old, \
        in your own words, and say why it is worth reading. Use only these facts:
        \(livro.Text_tratamento_erro)
        """
    }
}
