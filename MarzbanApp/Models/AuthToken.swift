//
//  AuthToken.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import Foundation

/// Authentication token response from Marzban API
struct AuthToken: Codable {
    let accessToken: String
    let tokenType: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
    }

    var bearerToken: String {
        return "\(tokenType) \(accessToken)"
    }
}

/// Login request body
struct LoginRequest: Codable {
    let username: String
    let password: String
}
