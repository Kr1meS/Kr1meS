//
//  User.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import Foundation

/// User model matching Marzban API response
struct User: Codable, Identifiable {
    let id: UUID = UUID()
    let username: String
    let status: UserStatus
    let usedTraffic: Int64
    let dataLimit: Int64?
    let dataNullLimit: Bool
    let expire: Date?
    let onHold: Bool
    let createdAt: Date
    let links: [String]
    let subscriptionUrl: String?
    let proxies: [Proxy]?

    enum CodingKeys: String, CodingKey {
        case username
        case status
        case usedTraffic = "used_traffic"
        case dataLimit = "data_limit"
        case dataNullLimit = "data_null_limit"
        case expire
        case onHold = "on_hold"
        case createdAt = "created_at"
        case links
        case subscriptionUrl = "subscription_url"
        case proxies
    }

    // Computed properties
    var trafficPercentage: Double {
        guard let limit = dataLimit, limit > 0 else { return 0 }
        return Double(usedTraffic) / Double(limit)
    }

    var formattedUsedTraffic: String {
        return ByteCountFormatter.string(fromByteCount: usedTraffic, countStyle: .binary)
    }

    var formattedDataLimit: String {
        guard let limit = dataLimit else { return "Unlimited" }
        return ByteCountFormatter.string(fromByteCount: limit, countStyle: .binary)
    }

    var isActive: Bool {
        return status == .active && !onHold
    }

    var daysUntilExpire: Int? {
        guard let expire = expire else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: expire).day
    }
}

enum UserStatus: String, Codable {
    case active
    case disabled
    case limited
    case expired
    case onHold = "on_hold"
}

struct Proxy: Codable, Identifiable {
    let id: UUID = UUID()
    let type: String
    let settings: ProxySettings

    enum CodingKeys: String, CodingKey {
        case type
        case settings
    }
}

struct ProxySettings: Codable {
    let address: String?
    let port: Int?
    let id: String?
    let flow: String?
    let encryption: String?
    let network: String?
    let security: String?
}
