//
//  AppState.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI
import Combine

/// Global app state manager
class AppState: ObservableObject {
    @Published var isAdminMode: Bool = false
    @Published var currentUser: User?
    @Published var serverURL: String = ""

    // User preferences
    @AppStorage("isDarkMode") var isDarkMode: Bool = true
    @AppStorage("enableNotifications") var enableNotifications: Bool = true
    @AppStorage("autoConnect") var autoConnect: Bool = false

    init() {
        loadServerURL()
    }

    func toggleMode() {
        withAnimation(.spring()) {
            isAdminMode.toggle()
        }
    }

    private func loadServerURL() {
        // Load from UserDefaults or use default
        if let savedURL = UserDefaults.standard.string(forKey: "serverURL") {
            serverURL = savedURL
        }
    }

    func saveServerURL(_ url: String) {
        serverURL = url
        UserDefaults.standard.set(url, forKey: "serverURL")
    }
}
