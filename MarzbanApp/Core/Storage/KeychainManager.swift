//
//  KeychainManager.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import Foundation
import Security

/// Secure storage manager using Keychain Services
class KeychainManager {
    static let shared = KeychainManager()

    private init() {}

    enum KeychainError: Error {
        case duplicateItem
        case itemNotFound
        case unexpectedStatus(OSStatus)
    }

    // MARK: - Save

    func save(key: String, value: String) throws {
        let data = value.data(using: .utf8)!

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        // Delete any existing item
        SecItemDelete(query as CFDictionary)

        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }
    }

    // MARK: - Load

    func load(key: String) throws -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                throw KeychainError.itemNotFound
            }
            throw KeychainError.unexpectedStatus(status)
        }

        guard let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else {
            throw KeychainError.unexpectedStatus(errSecInvalidData)
        }

        return string
    }

    // MARK: - Delete

    func delete(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unexpectedStatus(status)
        }
    }

    // MARK: - Convenience Methods

    func saveAuthToken(_ token: String) throws {
        try save(key: "authToken", value: token)
    }

    func loadAuthToken() -> String? {
        return try? load(key: "authToken")
    }

    func deleteAuthToken() {
        try? delete(key: "authToken")
    }

    func saveCredentials(username: String, password: String) throws {
        try save(key: "username", value: username)
        try save(key: "password", value: password)
    }

    func loadUsername() -> String? {
        return try? load(key: "username")
    }

    func loadPassword() -> String? {
        return try? load(key: "password")
    }

    func deleteCredentials() {
        try? delete(key: "username")
        try? delete(key: "password")
    }

    func clearAll() {
        deleteAuthToken()
        deleteCredentials()
    }
}
