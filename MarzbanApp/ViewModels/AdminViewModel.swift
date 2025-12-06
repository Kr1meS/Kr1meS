//
//  AdminViewModel.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI
import Combine

@MainActor
class AdminViewModel: ObservableObject {
    @Published var users: [User] = []
    @Published var systemStats: SystemStats?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let api = MarzbanAPI.shared

    // MARK: - Load Data

    func loadUsers() async {
        isLoading = true
        errorMessage = nil

        do {
            users = try await api.getUsers(offset: 0, limit: 100)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            print("Failed to load users: \(error)")
        }
    }

    func loadSystemStats() async {
        do {
            systemStats = try await api.getSystemStats()
        } catch {
            print("Failed to load system stats: \(error)")
        }
    }

    func refreshAll() async {
        await loadUsers()
        await loadSystemStats()
    }

    // MARK: - User Management

    func createUser(username: String, dataLimit: Int64?, expire: Date?) async {
        isLoading = true
        errorMessage = nil

        do {
            let request = UserCreateRequest(
                username: username,
                status: .active,
                dataLimit: dataLimit,
                expire: expire,
                proxies: nil
            )

            _ = try await api.createUser(request)
            await loadUsers() // Refresh list
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            print("Failed to create user: \(error)")
        }
    }

    func updateUser(username: String, status: UserStatus?, dataLimit: Int64?, expire: Date?) async {
        isLoading = true
        errorMessage = nil

        do {
            let request = UserUpdateRequest(
                status: status,
                dataLimit: dataLimit,
                expire: expire
            )

            _ = try await api.updateUser(username: username, request)
            await loadUsers() // Refresh list
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            print("Failed to update user: \(error)")
        }
    }

    func deleteUser(username: String) async {
        isLoading = true
        errorMessage = nil

        do {
            try await api.deleteUser(username: username)
            await loadUsers() // Refresh list
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            print("Failed to delete user: \(error)")
        }
    }

    // MARK: - Computed Properties

    var activeUsersCount: Int {
        users.filter { $0.isActive }.count
    }

    var totalTrafficUsed: Int64 {
        users.reduce(0) { $0 + $1.usedTraffic }
    }

    var formattedTotalTraffic: String {
        ByteCountFormatter.string(fromByteCount: totalTrafficUsed, countStyle: .binary)
    }
}
