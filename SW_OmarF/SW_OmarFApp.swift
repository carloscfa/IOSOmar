//
//  SW_OmarFApp.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import SwiftUI
import SwiftData

struct LaunchArguments {
    static var uiTestForcePortrait: Bool {
        ProcessInfo.processInfo.arguments.contains("--uitest-force-portrait")
    }
}

@main
struct SW_OmarFApp: App {
    
    @AppStorage("appTheme") private var appThemeRaw: String = AppData.appearance
    
    
    init () {
        let _ = DatabaseManager.shared
        
        let appearance = AppData.appearance
        
        appThemeRaw = appearance
    }
    
    
    private var colorScheme: ColorScheme? {
        
        switch AppAppearance(rawValue: appThemeRaw) ?? .system {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
    
    
    var body: some Scene {
        WindowGroup {
            MainVC()
                .preferredColorScheme(colorScheme)
        }
        .modelContainer(DatabaseManager.shared.container)
    }
}
