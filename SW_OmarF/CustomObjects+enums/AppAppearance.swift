//
//  AppAppearance.swift
//  SW_OmarF
//
//  Created by silenGSR on 7/12/25.
//


enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark
    
    var id: String { rawValue }
    
    var displayTitle: String {
        
        switch self {
        case .system: return prefixIsSelected + "apeSystem".localized
        case .light:  return prefixIsSelected + "apeLight".localized
        case .dark:   return prefixIsSelected + "apeDark".localized
        }
    }
    
    var systemImage: String {
        switch self {
        case .system: return "circle.righthalf.filled"
        case .light:  return "circle"
        case .dark:   return "circle.fill"
        }
    }
    
    private var prefixIsSelected:  String {
        
        if self.rawValue == AppData.appearance {
            return "✔︎  "
        }
        return ""
    }
}
