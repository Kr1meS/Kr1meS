//
//  MarzbanAPI.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import Foundation

/// API Client for Marzban Backend
class MarzbanAPI {
    static let shared = MarzbanAPI()

    private var baseURL: String = ""
    private var authToken: String?

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        return URLSession(configuration: config)
    }()

    private init() {}

    // MARK: - Configuration

    func configure(baseURL: String) {
        self.baseURL = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "/api", with: "") // Remove trailing /api if exists
    }

    func setAuthToken(_ token: String) {
        self.authToken = token
    }

    func clearAuthToken() {
        self.authToken = nil
    }

    // MARK: - Authentication

    func login(username: String, password: String) async throws -> AuthToken {
        let endpoint = "/api/admin/token"

        var components = URLComponents(string: baseURL + endpoint)!
        components.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password)
        ]

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        let token = try JSONDecoder().decode(AuthToken.self, from: data)
        return token
    }

    // MARK: - Users

    func getCurrentUser() async throws -> User {
        return try await request(endpoint: "/api/user/me", method: "GET")
    }

    func getUsers(offset: Int = 0, limit: Int = 50) async throws -> [User] {
        let endpoint = "/api/users?offset=\(offset)&limit=\(limit)"
        let response: UsersResponse = try await request(endpoint: endpoint, method: "GET")
        return response.users
    }

    func getUser(username: String) async throws -> User {
        return try await request(endpoint: "/api/user/\(username)", method: "GET")
    }

    func createUser(_ user: UserCreateRequest) async throws -> User {
        return try await request(endpoint: "/api/user", method: "POST", body: user)
    }

    func updateUser(username: String, _ user: UserUpdateRequest) async throws -> User {
        return try await request(endpoint: "/api/user/\(username)", method: "PUT", body: user)
    }

    func deleteUser(username: String) async throws {
        let _: EmptyResponse = try await request(endpoint: "/api/user/\(username)", method: "DELETE")
    }

    // MARK: - System

    func getSystemStats() async throws -> SystemStats {
        return try await request(endpoint: "/api/system", method: "GET")
    }

    // MARK: - Generic Request Handler

    private func request<T: Decodable>(
        endpoint: String,
        method: String,
        body: Encodable? = nil
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Add auth token if available
        if let token = authToken {
            request.setValue(token, forHTTPHeaderField: "Authorization")
        }

        // Add body if present
        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            // Try to decode error message
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw APIError.serverError(message: errorResponse.detail)
            }
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: data)
    }
}

// MARK: - Supporting Types

struct UsersResponse: Codable {
    let users: [User]
    let total: Int
}

struct UserCreateRequest: Codable {
    let username: String
    let status: UserStatus
    let dataLimit: Int64?
    let expire: Date?
    let proxies: [String: ProxySettings]?

    enum CodingKeys: String, CodingKey {
        case username
        case status
        case dataLimit = "data_limit"
        case expire
        case proxies
    }
}

struct UserUpdateRequest: Codable {
    let status: UserStatus?
    let dataLimit: Int64?
    let expire: Date?

    enum CodingKeys: String, CodingKey {
        case status
        case dataLimit = "data_limit"
        case expire
    }
}

struct EmptyResponse: Codable {}

struct ErrorResponse: Codable {
    let detail: String
}

// MARK: - API Errors

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case serverError(message: String)
    case decodingError
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .httpError(let code):
            return "HTTP Error: \(code)"
        case .serverError(let message):
            return message
        case .decodingError:
            return "Failed to decode response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
