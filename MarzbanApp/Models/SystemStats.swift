//
//  SystemStats.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import Foundation

/// System statistics from Marzban API
struct SystemStats: Codable {
    let version: String
    let memTotal: Int64
    let memUsed: Int64
    let cpuCores: Int
    let cpuUsage: Double
    let totalUser: Int
    let usersActive: Int
    let incomingBandwidth: Int64
    let outgoingBandwidth: Int64
    let incomingBandwidthSpeed: Int64
    let outgoingBandwidthSpeed: Int64

    enum CodingKeys: String, CodingKey {
        case version
        case memTotal = "mem_total"
        case memUsed = "mem_used"
        case cpuCores = "cpu_cores"
        case cpuUsage = "cpu_usage"
        case totalUser = "total_user"
        case usersActive = "users_active"
        case incomingBandwidth = "incoming_bandwidth"
        case outgoingBandwidth = "outgoing_bandwidth"
        case incomingBandwidthSpeed = "incoming_bandwidth_speed"
        case outgoingBandwidthSpeed = "outgoing_bandwidth_speed"
    }

    // Computed properties
    var memoryUsagePercentage: Double {
        guard memTotal > 0 else { return 0 }
        return Double(memUsed) / Double(memTotal)
    }

    var formattedMemoryUsed: String {
        return ByteCountFormatter.string(fromByteCount: memUsed, countStyle: .binary)
    }

    var formattedMemoryTotal: String {
        return ByteCountFormatter.string(fromByteCount: memTotal, countStyle: .binary)
    }

    var formattedIncomingSpeed: String {
        return "\(ByteCountFormatter.string(fromByteCount: incomingBandwidthSpeed, countStyle: .binary))/s"
    }

    var formattedOutgoingSpeed: String {
        return "\(ByteCountFormatter.string(fromByteCount: outgoingBandwidthSpeed, countStyle: .binary))/s"
    }
}
