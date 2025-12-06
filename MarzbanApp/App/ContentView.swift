//
//  ContentView.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            // Animated background gradient for Liquid Glass effect
            AnimatedGradientBackground()
                .ignoresSafeArea()

            if authViewModel.isAuthenticated {
                // Main app content after authentication
                if appState.isAdminMode {
                    AdminDashboardView()
                } else {
                    ClientDashboardView()
                }
            } else {
                // Authentication flow
                LoginView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
        .environmentObject(AppState())
}
