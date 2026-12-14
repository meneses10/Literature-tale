//
//  Narrator.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 12/12/26.
//
 
import FoundationModels
import SwiftUI
 
// Gera a explicação do livro com o FoundationModels.
// Para ficar mais "liso":
//  1. Começa a gerar CEDO (quando a cena da escola abre), não só quando a lousa aparece.
//  2. Limita o tamanho da resposta, para ela terminar mais rápido.
//  3. Tem um tempo máximo: se a IA não escrever nada a tempo, usa o texto reserva.
@Observable
final class Narrator {
    var text = ""
    var finished = false
 
    // Tempo máximo esperando a PRIMEIRA palavra. Passou disso: texto reserva.
    private let timeout: Duration = .seconds(15)
    // Limite de tamanho da resposta (~150 tokens ≈ 4 frases curtas)
    private let maxTokens = 150
    // Criatividade da IA (0 a 1): mais baixo = mais "comportado" e parecido entre uma vez e outra
    private let temperature = 0.4
 
    private var generation: Task<Void, Never>?
 
  
    func prepare(_ livro: Livro) {
        guard generation == nil else { return }
        text = ""
        finished = false
 
        generation = Task {
            await generate(livro)
            finish(livro)
        }
 
        Task {
            try? await Task.sleep(for: timeout)
            if text.isEmpty && !finished {
                print("Narrator: a IA demorou demais, usando o texto reserva.")
                generation?.cancel()
            }
        }
    }
    func explicar(_ livro: Livro) async {
           prepare(livro)
           await generation?.value
       }
 
    private func generate(_ livro: Livro) async {
        guard Authentication.estaDisponivel, #available(iOS 26, *) else { return }
 
        do {
            let modelo = SystemLanguageModel(guardrails: .permissiveContentTransformations)
            let sessao = LanguageModelSession(model: modelo, instructions: Instructions.Behavior_IA)
 
            let opcoes = GenerationOptions(temperature: temperature, maximumResponseTokens: maxTokens)
            let fluxo = sessao.streamResponse(to: Instructions.pedido_IA(sobre: livro), options: opcoes)
 
            for try await parcial in fluxo {
                text = parcial.content
            }
        } catch {
            // Inclui o cancelamento do "vigia" quando passa do tempo
            print("Narrator: erro ao gerar explicação: \(error)")
            text = ""
        }
    }
 
    private func finish(_ livro: Livro) {
        if text.isEmpty {
            text = livro.Text_tratamento_erro
        }
        finished = true
    }
}
 
