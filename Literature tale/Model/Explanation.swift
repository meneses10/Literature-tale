//
//  Explanation.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 12/12/26.
//


//Todas as informações dos livros irão ficar aqui nessa parte.
import Foundation
struct Livro{
    let title: String
    let author: String
    let Text_tratamento_erro: String
    //Livro do pai
    static let Cortico = Livro (
        title:"O cortiço",
        author:"Aluísio Azevedi",
        Text_tratamento_erro: """
        dfdsfdsffskalndsk;acnks;ac;ksdack;dacdmack;dmcm;kcmdc
cmd clmdsmnckldsmnckldsnlcdskcndlsckds
nclkdsn ck;dsnc;ksdcmdsk;cm;dksc;dsmkmc;mdscmdsmc
kcnsk;mck;smc;dsmc;dsc
"""
    )
    
    //Livro da mãe
    static let Alienista = Livro(
       title: "O Alienista",
       author: "Machado de Assis",
       Text_tratamento_erro: """
       adfdaasdsadsadsasf;kdmvkflvmnfakpvnfepvnefpkvnvpknkvdvn
       sdv
       dsvsdnv;kdsnvk;dsnvd;ksnvkd;snvkds;vdskvnds;vkdsnv
       kvndsk;vnds;kvnds;kvnds
       """
    )
}
