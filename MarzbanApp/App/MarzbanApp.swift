//
//  MarzbanApp.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

@main
struct MarzbanApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(appState)
                .preferredColorScheme(.dark) // Liquid Glass looks better in dark mode
        }
    }
}
