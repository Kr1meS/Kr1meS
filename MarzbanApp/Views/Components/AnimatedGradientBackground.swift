//
//  AnimatedGradientBackground.swift
//  Marzban iOS Dashboard
//
//  Created on 06.12.2024
//

import SwiftUI

/// Animated gradient background for Liquid Glass effect
struct AnimatedGradientBackground: View {
    @State private var animateGradient = false

    private let colors: [Color] = [
        Color(red: 0.1, green: 0.1, blue: 0.3),
        Color(red: 0.2, green: 0.0, blue: 0.3),
        Color(red: 0.0, green: 0.1, blue: 0.2),
        Color(red: 0.1, green: 0.0, blue: 0.2)
    ]

    var body: some View {
        LinearGradient(
            colors: colors,
            startPoint: animateGradient ? .topLeading : .bottomLeading,
            endPoint: animateGradient ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .easeInOut(duration: 5.0)
                .repeatForever(autoreverses: true)
            ) {
                animateGradient.toggle()
            }
        }
    }
}

#Preview {
    AnimatedGradientBackground()
}
