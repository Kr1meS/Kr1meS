//
//  LoginView.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var serverURL: String = ""
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var showError: Bool = false

    var body: some View {
        ZStack {
            // Animated background
            AnimatedGradientBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 30) {
                    Spacer()
                        .frame(height: 60)

                    // Logo and title
                    VStack(spacing: 16) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("Marzban Dashboard")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)

                        Text("Secure VPN Management")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()
                        .frame(height: 40)

                    // Login form
                    GlassCard(padding: 24) {
                        VStack(spacing: 20) {
                            Text("Sign In")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            GlassTextField(
                                placeholder: "Server URL",
                                icon: "server.rack",
                                text: $serverURL
                            )
                            .keyboardType(.URL)

                            GlassTextField(
                                placeholder: "Username",
                                icon: "person.fill",
                                text: $username
                            )

                            GlassTextField(
                                placeholder: "Password",
                                icon: "lock.fill",
                                text: $password,
                                isSecure: true
                            )

                            if let error = authViewModel.errorMessage {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text(error)
                                        .font(.system(size: 14))
                                        .foregroundColor(.red)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 8)
                            }

                            GlassButton(
                                title: "Login",
                                icon: "arrow.right.circle.fill",
                                action: handleLogin,
                                isLoading: authViewModel.isLoading
                            )
                            .padding(.top, 10)
                        }
                    }

                    // Info section
                    VStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(.white.opacity(0.7))
                            Text("Use your admin credentials to manage users")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(.white.opacity(0.7))
                            Text("Your credentials are securely stored in Keychain")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(.horizontal)

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            loadSavedCredentials()
        }
    }

    private func handleLogin() {
        // Validate inputs
        guard !serverURL.isEmpty else {
            authViewModel.errorMessage = "Please enter server URL"
            return
        }

        guard !username.isEmpty else {
            authViewModel.errorMessage = "Please enter username"
            return
        }

        guard !password.isEmpty else {
            authViewModel.errorMessage = "Please enter password"
            return
        }

        // Perform login
        Task {
            await authViewModel.login(
                serverURL: serverURL,
                username: username,
                password: password
            )
        }
    }

    private func loadSavedCredentials() {
        // Load saved server URL
        if let savedURL = UserDefaults.standard.string(forKey: "serverURL") {
            serverURL = savedURL
        }

        // Load saved username
        if let savedUsername = KeychainManager.shared.loadUsername() {
            username = savedUsername
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
