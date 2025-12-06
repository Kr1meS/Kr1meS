//
//  AdminDashboardView.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

struct AdminDashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState
    @StateObject private var adminViewModel = AdminViewModel()
    @State private var showCreateUser = false

    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // System Stats Cards
                        systemStatsSection

                        // Users Overview
                        usersOverviewSection

                        // Users List
                        usersListSection

                        Spacer()
                            .frame(height: 40)
                    }
                    .padding()
                }
                .refreshable {
                    await adminViewModel.refreshAll()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Admin Panel")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Marzban Management")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            appState.toggleMode()
                        }) {
                            Label("Client Mode", systemImage: "person.fill")
                        }

                        Button(action: {
                            Task {
                                await adminViewModel.refreshAll()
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
            .task {
                await adminViewModel.refreshAll()
            }
            .sheet(isPresented: $showCreateUser) {
                CreateUserView(adminViewModel: adminViewModel)
            }
        }
    }

    // MARK: - System Stats Section

    private var systemStatsSection: some View {
        VStack(spacing: 16) {
            if let stats = adminViewModel.systemStats {
                HStack(spacing: 16) {
                    systemStatCard(
                        title: "CPU Usage",
                        value: "\(Int(stats.cpuUsage))%",
                        icon: "cpu",
                        color: .blue
                    )

                    systemStatCard(
                        title: "Memory",
                        value: "\(Int(stats.memoryUsagePercentage * 100))%",
                        icon: "memorychip",
                        color: .purple
                    )
                }

                HStack(spacing: 16) {
                    systemStatCard(
                        title: "Download",
                        value: stats.formattedIncomingSpeed,
                        icon: "arrow.down.circle.fill",
                        color: .green
                    )

                    systemStatCard(
                        title: "Upload",
                        value: stats.formattedOutgoingSpeed,
                        icon: "arrow.up.circle.fill",
                        color: .orange
                    )
                }
            }
        }
    }

    // MARK: - Users Overview Section

    private var usersOverviewSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "person.3.fill")
                        .foregroundColor(.cyan)
                    Text("Users Overview")
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()

                    Button(action: {
                        showCreateUser = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.green)
                            .font(.title3)
                    }
                }

                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(adminViewModel.users.count)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("Total Users")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Divider()
                        .frame(height: 40)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(adminViewModel.activeUsersCount)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                        Text("Active")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Divider()
                        .frame(height: 40)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(adminViewModel.formattedTotalTraffic)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        Text("Total Traffic")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
        }
    }

    // MARK: - Users List Section

    private var usersListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Users")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 4)

            if adminViewModel.isLoading && adminViewModel.users.isEmpty {
                GlassCard {
                    HStack {
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        Spacer()
                    }
                    .padding()
                }
            } else if adminViewModel.users.isEmpty {
                GlassCard {
                    VStack(spacing: 12) {
                        Image(systemName: "person.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.5))
                        Text("No users found")
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                }
            } else {
                ForEach(adminViewModel.users) { user in
                    NavigationLink(destination: UserDetailView(user: user, adminViewModel: adminViewModel)) {
                        UserRowView(user: user)
                    }
                }
            }
        }
    }

    // MARK: - System Stat Card

    private func systemStatCard(title: String, value: String, icon: String, color: Color) -> some View {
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
}

// MARK: - User Row View

struct UserRowView: View {
    let user: User

    var body: some View {
        GlassCard(padding: 16) {
            HStack(spacing: 12) {
                // Status indicator
                Circle()
                    .fill(user.isActive ? Color.green : Color.red)
                    .frame(width: 10, height: 10)

                VStack(alignment: .leading, spacing: 4) {
                    Text(user.username)
                        .font(.headline)
                        .foregroundColor(.white)

                    HStack(spacing: 8) {
                        Text(user.formattedUsedTraffic)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))

                        if let days = user.daysUntilExpire {
                            Text("•")
                                .foregroundColor(.white.opacity(0.5))
                            Text("\(days)d left")
                                .font(.caption)
                                .foregroundColor(days < 7 ? .orange : .white.opacity(0.7))
                        }
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.5))
                    .font(.caption)
            }
        }
    }
}

#Preview {
    AdminDashboardView()
        .environmentObject(AuthViewModel())
        .environmentObject(AppState())
}
