//
//  GlassTextField.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

/// Glassmorphic text field
struct GlassTextField: View {
    let placeholder: String
    let icon: String
    @Binding var text: String
    var isSecure: Bool = false

    @State private var isSecureVisible: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 20)

            if isSecure && !isSecureVisible {
                SecureField(placeholder, text: $text)
                    .foregroundColor(.white)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            } else {
                TextField(placeholder, text: $text)
                    .foregroundColor(.white)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }

            if isSecure {
                Button(action: {
                    isSecureVisible.toggle()
                }) {
                    Image(systemName: isSecureVisible ? "eye.slash" : "eye")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

#Preview {
    ZStack {
        AnimatedGradientBackground()

        VStack(spacing: 20) {
            GlassTextField(
                placeholder: "Enter username",
                icon: "person",
                text: .constant("")
            )

            GlassTextField(
                placeholder: "Enter password",
                icon: "lock",
                text: .constant(""),
                isSecure: true
            )

            GlassTextField(
                placeholder: "Server URL",
                icon: "globe",
                text: .constant("")
            )
        }
        .padding()
    }
}
