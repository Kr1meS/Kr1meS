//
//  AuthViewModel.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var currentUser: User?

    private let api = MarzbanAPI.shared
    private let keychain = KeychainManager.shared

    init() {
        checkExistingAuth()
    }

    // MARK: - Authentication

    func login(serverURL: String, username: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            // Configure API with server URL
            api.configure(baseURL: serverURL)

            // Attempt login
            let token = try await api.login(username: username, password: password)

            // Save token to keychain
            try keychain.saveAuthToken(token.bearerToken)
            try keychain.saveCredentials(username: username, password: password)

            // Save server URL
            UserDefaults.standard.set(serverURL, forKey: "serverURL")

            // Set token in API client
            api.setAuthToken(token.bearerToken)

            // Fetch current user data
            let user = try await api.getCurrentUser()
            currentUser = user

            // Update state
            isAuthenticated = true
            isLoading = false

        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            print("Login error: \(error)")
        }
    }

    func logout() {
        // Clear keychain
        keychain.clearAll()

        // Clear API token
        api.clearAuthToken()

        // Update state
        isAuthenticated = false
        currentUser = nil
    }

    // MARK: - Auto-login

    private func checkExistingAuth() {
        guard let token = keychain.loadAuthToken(),
              let serverURL = UserDefaults.standard.string(forKey: "serverURL") else {
            return
        }

        // Configure API
        api.configure(baseURL: serverURL)
        api.setAuthToken(token)

        // Verify token is still valid
        Task {
            do {
                let user = try await api.getCurrentUser()
                currentUser = user
                isAuthenticated = true
            } catch {
                // Token expired or invalid, clear everything
                logout()
            }
        }
    }

    // MARK: - Refresh User Data

    func refreshUserData() async {
        guard isAuthenticated else { return }

        do {
            let user = try await api.getCurrentUser()
            currentUser = user
        } catch {
            print("Failed to refresh user data: \(error)")
        }
    }
}
