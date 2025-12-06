//
//  ClientDashboardView.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

struct ClientDashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState
    @StateObject private var vpnManager = VPNManager()

    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header with user info
                        headerSection

                        // VPN Connection Card
                        vpnConnectionCard

                        // Statistics Cards
                        statisticsSection

                        // Subscription Info
                        if let user = authViewModel.currentUser {
                            subscriptionCard(user: user)
                        }

                        Spacer()
                            .frame(height: 40)
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Dashboard")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        if authViewModel.currentUser?.status == .active {
                            Button(action: {
                                appState.toggleMode()
                            }) {
                                Label("Admin Mode", systemImage: "person.badge.key")
                            }
                        }

                        Button(action: {
                            Task {
                                await authViewModel.refreshUserData()
                            }
                        }) {
                            Label("Refresh", systemImage: "arrow.clockwise")
                        }

                        Divider()

                        Button(role: .destructive, action: {
                            authViewModel.logout()
                        }) {
                            Label("Logout", systemImage: "arrow.right.square")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.white)
                            .font(.title3)
                    }
                }
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        GlassCard {
            HStack(spacing: 16) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)

                    Image(systemName: "person.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.white)
                }

                // User info
                VStack(alignment: .leading, spacing: 4) {
                    Text(authViewModel.currentUser?.username ?? "User")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    HStack(spacing: 6) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 8, height: 8)

                        Text(statusText)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }

                Spacer()
            }
        }
    }

    // MARK: - VPN Connection Card

    private var vpnConnectionCard: View {
        GlassCard {
            VStack(spacing: 20) {
                // Status indicator
                ZStack {
                    Circle()
                        .stroke(
                            vpnManager.isConnected ? Color.green : Color.gray.opacity(0.3),
                            lineWidth: 8
                        )
                        .frame(width: 120, height: 120)

                    VStack(spacing: 8) {
                        Image(systemName: vpnManager.isConnected ? "checkmark.shield.fill" : "shield.slash")
                            .font(.system(size: 40))
                            .foregroundColor(vpnManager.isConnected ? .green : .white.opacity(0.5))

                        Text(vpnManager.isConnected ? "Connected" : "Disconnected")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.vertical, 10)

                // Connect button
                GlassButton(
                    title: vpnManager.isConnected ? "Disconnect" : "Connect",
                    icon: vpnManager.isConnected ? "stop.circle.fill" : "play.circle.fill",
                    action: toggleVPN,
                    isLoading: vpnManager.isConnecting,
                    style: vpnManager.isConnected ? .destructive : .primary
                )

                if vpnManager.isConnected {
                    // Connection time
                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(.white.opacity(0.7))
                        Text("Connected: \(vpnManager.connectionDuration)")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
        }
    }

    // MARK: - Statistics Section

    private var statisticsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                statCard(
                    title: "Download",
                    value: formatBytes(vpnManager.downloadSpeed),
                    icon: "arrow.down.circle.fill",
                    color: .blue
                )

                statCard(
                    title: "Upload",
                    value: formatBytes(vpnManager.uploadSpeed),
                    icon: "arrow.up.circle.fill",
                    color: .purple
                )
            }

            if let user = authViewModel.currentUser {
                trafficUsageCard(user: user)
            }
        }
    }

    // MARK: - Stat Card

    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title2)

                    Spacer()
                }

                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }

    // MARK: - Traffic Usage Card

    private func trafficUsageCard(user: User) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(.cyan)
                    Text("Traffic Usage")
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()

                    Text("\(Int(user.trafficPercentage * 100))%")
                        .font(.headline)
                        .foregroundColor(.white)
                }

                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 12)

                        RoundedRectangle(cornerRadius: 8)
                            .fill(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * user.trafficPercentage, height: 12)
                    }
                }
                .frame(height: 12)

                HStack {
                    Text("\(user.formattedUsedTraffic) used")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))

                    Spacer()

                    Text("\(user.formattedDataLimit) total")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
    }

    // MARK: - Subscription Card

    private func subscriptionCard(user: User) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "calendar.circle.fill")
                        .foregroundColor(.orange)
                    Text("Subscription")
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()
                }

                if let days = user.daysUntilExpire {
                    HStack {
                        Text("Expires in")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))

                        Spacer()

                        Text("\(days) days")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(days < 7 ? .orange : .green)
                    }
                } else {
                    Text("No expiration")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }

                if let expire = user.expire {
                    Text("Expires: \(expire, style: .date)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
    }

    // MARK: - Helper Properties

    private var statusColor: Color {
        guard let user = authViewModel.currentUser else { return .gray }
        return user.isActive ? .green : .red
    }

    private var statusText: String {
        guard let user = authViewModel.currentUser else { return "Unknown" }
        return user.isActive ? "Active" : user.status.rawValue.capitalized
    }

    // MARK: - Actions

    private func toggleVPN() {
        if vpnManager.isConnected {
            vpnManager.disconnect()
        } else {
            // Get user's subscription URL or first link
            if let subscriptionUrl = authViewModel.currentUser?.subscriptionUrl {
                vpnManager.connect(configURL: subscriptionUrl)
            } else if let firstLink = authViewModel.currentUser?.links.first {
                vpnManager.connect(configURL: firstLink)
            }
        }
    }

    private func formatBytes(_ bytes: Int64) -> String {
        return ByteCountFormatter.string(fromByteCount: bytes, countStyle: .binary) + "/s"
    }
}

#Preview {
    ClientDashboardView()
        .environmentObject(AuthViewModel())
        .environmentObject(AppState())
}
