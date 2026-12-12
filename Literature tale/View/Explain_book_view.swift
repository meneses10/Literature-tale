//
//  Explain_book_view.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 12/12/26.
//

import SwiftUI

struct Explain_book_view: View {
    
    var body: some View {
        ZStack{
            Image("Lousa_preto_branco")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    Explain_book_view()
}
