//
//  CreateUserView.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

struct CreateUserView: View {
    @ObservedObject var adminViewModel: AdminViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var username: String = ""
    @State private var dataLimit: String = "10"
    @State private var hasExpiry: Bool = true
    @State private var expiryDays: String = "30"

    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Icon
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .padding(.top, 20)

                        Text("Create New User")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        // Form
                        GlassCard(padding: 24) {
                            VStack(spacing: 20) {
                                // Username
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Username")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)

                                    GlassTextField(
                                        placeholder: "Enter username",
                                        icon: "person",
                                        text: $username
                                    )
                                }

                                Divider()
                                    .background(Color.white.opacity(0.3))

                                // Data Limit
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Data Limit (GB)")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)

                                    GlassTextField(
                                        placeholder: "Enter data limit in GB",
                                        icon: "chart.bar",
                                        text: $dataLimit
                                    )
                                    .keyboardType(.decimalPad)

                                    Text("Leave 0 for unlimited data")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                }

                                Divider()
                                    .background(Color.white.opacity(0.3))

                                // Expiry
                                VStack(alignment: .leading, spacing: 12) {
                                    Toggle(isOn: $hasExpiry) {
                                        Text("Set Expiry Date")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                    }
                                    .tint(.blue)

                                    if hasExpiry {
                                        GlassTextField(
                                            placeholder: "Days until expiry",
                                            icon: "calendar",
                                            text: $expiryDays
                                        )
                                        .keyboardType(.numberPad)

                                        if let days = Int(expiryDays), days > 0 {
                                            let expiryDate = Calendar.current.date(byAdding: .day, value: days, to: Date())!
                                            Text("Expires on: \(expiryDate, style: .date)")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.7))
                                        }
                                    }
                                }
                            }
                        }

                        // Actions
                        VStack(spacing: 12) {
                            GlassButton(
                                title: "Create User",
                                icon: "checkmark.circle.fill",
                                action: createUser,
                                isLoading: adminViewModel.isLoading
                            )

                            Button(action: {
                                dismiss()
                            }) {
                                Text("Cancel")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            }
                        }

                        if let error = adminViewModel.errorMessage {
                            GlassCard {
                                HStack(spacing: 12) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text(error)
                                        .font(.subheadline)
                                        .foregroundColor(.red)
                                }
                            }
                        }

                        Spacer()
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Actions

    private func createUser() {
        // Validate username
        guard !username.isEmpty else {
            adminViewModel.errorMessage = "Please enter a username"
            return
        }

        // Parse data limit
        let dataLimitBytes: Int64?
        if let gb = Double(dataLimit), gb > 0 {
            dataLimitBytes = Int64(gb * 1_073_741_824) // GB to bytes
        } else {
            dataLimitBytes = nil // Unlimited
        }

        // Calculate expiry date
        let expiryDate: Date?
        if hasExpiry, let days = Int(expiryDays), days > 0 {
            expiryDate = Calendar.current.date(byAdding: .day, value: days, to: Date())
        } else {
            expiryDate = nil
        }

        // Create user
        Task {
            await adminViewModel.createUser(
                username: username,
                dataLimit: dataLimitBytes,
                expire: expiryDate
            )

            if adminViewModel.errorMessage == nil {
                dismiss()
            }
        }
    }
}

#Preview {
    CreateUserView(adminViewModel: AdminViewModel())
}
