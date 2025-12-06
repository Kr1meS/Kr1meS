//
//  GlassButton.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

/// Glassmorphic button with haptic feedback
struct GlassButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isLoading: Bool = false
    var style: ButtonStyle = .primary

    enum ButtonStyle {
        case primary
        case secondary
        case destructive

        var gradient: LinearGradient {
            switch self {
            case .primary:
                return LinearGradient(
                    colors: [
                        Color.blue.opacity(0.6),
                        Color.purple.opacity(0.6)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            case .secondary:
                return LinearGradient(
                    colors: [
                        Color.gray.opacity(0.4),
                        Color.gray.opacity(0.2)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            case .destructive:
                return LinearGradient(
                    colors: [
                        Color.red.opacity(0.6),
                        Color.orange.opacity(0.6)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            }
        }
    }

    var body: some View {
        Button(action: {
            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(style.gradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
        }
        .disabled(isLoading)
    }
}

#Preview {
    ZStack {
        AnimatedGradientBackground()

        VStack(spacing: 20) {
            GlassButton(
                title: "Primary Button",
                icon: "arrow.right",
                action: {}
            )

            GlassButton(
                title: "Secondary",
                icon: "gear",
                action: {},
                style: .secondary
            )

            GlassButton(
                title: "Delete",
                icon: "trash",
                action: {},
                style: .destructive
            )

            GlassButton(
                title: "Loading",
                icon: nil,
                action: {},
                isLoading: true
            )
        }
        .padding()
    }
}
