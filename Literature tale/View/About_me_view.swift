//
//  About_me_view.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 09/12/26.
//

import SwiftUI

struct About_me_view: View {
    var body: some View {
        ZStack{
            Image("About_me")
                .resizable()
                .ignoresSafeArea()
                .accessibilityHidden(true)
            
            Text("""
                Hello, my name is Carlos Eduardo and I from in Fortaleza, CE. 
                I study in Federal Institute of Ceará and I Dev IOS in a Apple developer Academy.
                
                This is my project for Swift Student Challenge and I drew inspiration in history of my parents with education, as well as from books that left a mark on me. 
                
                I was also inspired in theories by Paulo Freire and the philosopher Leandro Karnal  on the role of parents in a education.
                
                " The child is architect of thein own life".  
                                                                     -Paulo Freire.
                """)
                .font(.system(size: 30))
                .bold()
                .foregroundStyle(.white)
                .frame(width: 600)
                .lineLimit(nil)
        }
        
        
    }
    
}

//struct Desenho: View{
//    var body: some View{
//        Text("adsadasdsadsadsadsadsdsada")
//            .multilineTextAlignment(.center)
//    }
//}
#Preview {
    About_me_view()
}
