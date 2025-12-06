//
//  UserDetailView.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

struct UserDetailView: View {
    let user: User
    @ObservedObject var adminViewModel: AdminViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirmation = false

    var body: some View {
        ZStack {
            AnimatedGradientBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // User header
                    userHeaderCard

                    // Traffic info
                    trafficCard

                    // Subscription info
                    subscriptionCard

                    // Links
                    if !user.links.isEmpty {
                        linksCard
                    }

                    // Actions
                    actionsCard

                    Spacer()
                        .frame(height: 40)
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(user.username)
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
        .alert("Delete User", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                Task {
                    await adminViewModel.deleteUser(username: user.username)
                    dismiss()
                }
            }
        } message: {
            Text("Are you sure you want to delete \(user.username)? This action cannot be undone.")
        }
    }

    // MARK: - User Header Card

    private var userHeaderCard: some View {
        GlassCard {
            VStack(spacing: 16) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: user.isActive ? [.blue, .purple] : [.gray, .gray.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)

                    Image(systemName: "person.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                }

                // Username
                Text(user.username)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                // Status badge
                HStack(spacing: 8) {
                    Circle()
                        .fill(user.isActive ? Color.green : Color.red)
                        .frame(width: 8, height: 8)

                    Text(user.status.rawValue.capitalized)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                )
            }
        }
    }

    // MARK: - Traffic Card

    private var trafficCard: some View {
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
                            .frame(width: geometry.size.width * min(user.trafficPercentage, 1.0), height: 12)
                    }
                }
                .frame(height: 12)

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Used")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                        Text(user.formattedUsedTraffic)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Total")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                        Text(user.formattedDataLimit)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }

    // MARK: - Subscription Card

    private var subscriptionCard: some View {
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

                Divider()
                    .background(Color.white.opacity(0.3))

                // Created at
                infoRow(title: "Created", value: user.createdAt, style: .date)

                // Expire date
                if let expire = user.expire {
                    infoRow(title: "Expires", value: expire, style: .date)

                    if let days = user.daysUntilExpire {
                        HStack {
                            Text("Days remaining")
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                            Text("\(days) days")
                                .fontWeight(.semibold)
                                .foregroundColor(days < 7 ? .orange : .green)
                        }
                        .font(.subheadline)
                    }
                } else {
                    HStack {
                        Text("Expire date")
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text("No expiration")
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                    .font(.subheadline)
                }

                // On hold status
                if user.onHold {
                    HStack {
                        Image(systemName: "pause.circle.fill")
                            .foregroundColor(.orange)
                        Text("Account is on hold")
                            .foregroundColor(.orange)
                    }
                    .font(.caption)
                }
            }
        }
    }

    // MARK: - Links Card

    private var linksCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "link.circle.fill")
                        .foregroundColor(.blue)
                    Text("Connection Links")
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()
                }

                Divider()
                    .background(Color.white.opacity(0.3))

                ForEach(user.links.indices, id: \.self) { index in
                    HStack(spacing: 12) {
                        Image(systemName: "doc.on.doc")
                            .foregroundColor(.white.opacity(0.7))

                        Text("Link \(index + 1)")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))

                        Spacer()

                        Button(action: {
                            UIPasteboard.general.string = user.links[index]
                            // Haptic feedback
                            let generator = UINotificationFeedbackGenerator()
                            generator.notificationOccurred(.success)
                        }) {
                            Image(systemName: "doc.on.clipboard")
                                .foregroundColor(.blue)
                        }
                    }
                }

                if let subscriptionUrl = user.subscriptionUrl {
                    Divider()
                        .background(Color.white.opacity(0.3))

                    HStack(spacing: 12) {
                        Image(systemName: "qrcode")
                            .foregroundColor(.white.opacity(0.7))

                        Text("Subscription URL")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))

                        Spacer()

                        Button(action: {
                            UIPasteboard.general.string = subscriptionUrl
                            let generator = UINotificationFeedbackGenerator()
                            generator.notificationOccurred(.success)
                        }) {
                            Image(systemName: "doc.on.clipboard")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Actions Card

    private var actionsCard: some View {
        VStack(spacing: 12) {
            GlassButton(
                title: user.status == .active ? "Disable User" : "Enable User",
                icon: user.status == .active ? "pause.circle" : "play.circle",
                action: {
                    Task {
                        let newStatus: UserStatus = user.status == .active ? .disabled : .active
                        await adminViewModel.updateUser(
                            username: user.username,
                            status: newStatus,
                            dataLimit: user.dataLimit,
                            expire: user.expire
                        )
                    }
                },
                style: .secondary
            )

            GlassButton(
                title: "Delete User",
                icon: "trash",
                action: {
                    showDeleteConfirmation = true
                },
                style: .destructive
            )
        }
    }

    // MARK: - Helper Views

    private func infoRow(title: String, value: Date, style: Text.DateStyle) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(value, style: style)
                .fontWeight(.semibold)
                .foregroundColor(.white)
        }
        .font(.subheadline)
    }
}

#Preview {
    NavigationView {
        UserDetailView(
            user: User(
                username: "testuser",
                status: .active,
                usedTraffic: 5_000_000_000,
                dataLimit: 10_000_000_000,
                dataNullLimit: false,
                expire: Date().addingTimeInterval(30 * 24 * 60 * 60),
                onHold: false,
                createdAt: Date(),
                links: ["vmess://test", "vless://test"],
                subscriptionUrl: "https://example.com/sub",
                proxies: nil
            ),
            adminViewModel: AdminViewModel()
        )
    }
}
