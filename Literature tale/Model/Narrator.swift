//
//  Narrator.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 12/12/26.
//

import FoundationModels
import SwiftUI

@Observable
final class Narrator{
    var text = ""
    var finished = false
    func explicar(_ livro: Livro) async {
        text = ""
        finished = false
        
        
        if Authentication.estaDisponivel, #available(iOS 26, *) {
            do {
                let modelo = SystemLanguageModel(guardrails: .permissiveContentTransformations)
                
                let sessao = LanguageModelSession(instructions: Instructions.Behavior_IA)
                
                
                let fluxo = sessao.streamResponse(to: Instructions.pedido_IA(sobre: livro))
                
                for try await parcial in fluxo {
                    text = parcial.content
                }
            }
            catch{
                print("NarradorIA: erro ao gerar explicação: \(error)")
                text = ""
            }
        }
        if text.isEmpty{
            Text(livro.Text_tratamento_erro)
        }
        finished = true
    }
    
    
    
}
