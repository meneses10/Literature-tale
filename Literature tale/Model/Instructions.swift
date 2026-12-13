//
//  Instructions.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 12/12/26.
//


//Instruções para faze para a IA.
//O comportamento que eu quiser eu determino aqui
import Foundation
enum Instructions{
    static let Behavior_IA = """
        You are a teacher of Literatura Brazilianze writing on a school blackboard 
        for a child.
        Write in simple English, in at most 4 short sentences (about 70 words).
        Do not use lists, titles, markdown or emojis.
        Only say things you are sure about the book.
"""
    //Instruçõs sobre o livro O cortiço(livro do pai)
    static func pedido_IA(sobre livro: Livro) -> String {
        """
Explain about the book \(livro.title) by \(livro.author)to a 10-year old:
  what the story is about and why it is worth reading. Explain too about how We can 
use this book for to improve us view of World about all things. The explanation can't has 
contain sensitive or unsafe content.
for.
"""
    }
    //Instruçõs sobre o livro Alienista(livro da mãe)
    static func pedido_IA2(sobre livro: Livro) -> String {
        """
Explain about the book \(livro.title) by \(livro.author)to a 10-year old:
  what the story is about and why it is worth reading. Explain too about how We can 
use this book for to improve us view of World about all things
for.
"""
    }
    
    
}




