//
//  Authentication_Foundation_Models.swift
//  Literature tale
//
//  Created by Carlos Eduardo de Sousa Meneses on 12/12/26.
//

import FoundationModels
import Foundation

enum Authentication {
    // true quando o código está rodando no Preview do Xcode
    static var isRunningInPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }
    
    static var estaDisponivel: Bool{
        if isRunningInPreview{
            return false
        }
        if #available(iOS 26, *){
            return SystemLanguageModel.default.isAvailable
        }
        return false
    }
    static var motivo: String {
        guard #available(iOS 26, *) else {
            return "Apple Intelligence needs iOS 26 or later."
        }
        
        switch SystemLanguageModel.default.availability {
        case .available:
            return "Apple Intelligence is ready."
        case .unavailable(.deviceNotEligible):
            return "This iPad does not support Apple Intelligence."
        case .unavailable(.appleIntelligenceNotEnabled):
            return "Apple Intelligence is turned off in Settings."
        case .unavailable(.modelNotReady):
            return "The Apple Intelligence model is still downloading."
        case .unavailable:
            // Qualquer motivo novo que a Apple criar no futuro
            return "Apple Intelligence is not available right now."
        }
    }
}

