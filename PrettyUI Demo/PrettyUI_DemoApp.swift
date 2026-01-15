//
//  PrettyUI_DemoApp.swift
//  PrettyUI Demo
//
//  Entry point for the PrettyUI demo application.
//

import SwiftUI
import PrettyUI

@main
struct PrettyUI_DemoApp: App {
    @StateObject private var toastManager = PToastManager()
    @AppStorage("selectedTheme") private var selectedTheme = "sky"
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(toastManager)
                .prettyTheme(currentTheme)
                .pPopoverRoot()
                .pToastContainer(manager: toastManager)
        }
    }
    
    private var currentTheme: PrettyTheme {
        switch selectedTheme {
        case "indigo":
            return .indigo
        case "emerald":
            return .emerald
        case "amber":
            return .amber
        default:
            return .sky
        }
    }
}
