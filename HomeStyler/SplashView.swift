import SwiftUI

struct SplashView: View {
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var circleScale: CGFloat = 0.1
    @State private var circleOpacity: Double = 0.6
    @State private var particle1Offset: CGSize = .zero
    @State private var particle2Offset: CGSize = .zero
    @State private var particle3Offset: CGSize = .zero
    @State private var particleOpacity: Double = 0

    var body: some View {
        ZStack {
            // Background
            Color.warmBackground
                .ignoresSafeArea()

            // Decorative circles
            Circle()
                .fill(Color.appTerracotta.opacity(0.12))
                .frame(width: 320, height: 320)
                .scaleEffect(circleScale)
                .opacity(circleOpacity)
                .offset(x: -60, y: -80)

            Circle()
                .fill(Color.appOlive.opacity(0.10))
                .frame(width: 220, height: 220)
                .scaleEffect(circleScale * 0.8)
                .opacity(circleOpacity)
                .offset(x: 80, y: 100)

            // Floating particles
            ForEach(0..<6, id: \.self) { i in
                Circle()
                    .fill(particleColor(index: i))
                    .frame(width: CGFloat.random(in: 6...14), height: CGFloat.random(in: 6...14))
                    .opacity(particleOpacity)
                    .offset(particleOffset(index: i))
            }

            // Main content
            VStack(spacing: 24) {
                // House icon
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [Color.appTerracotta, Color.appTerracotta.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 110, height: 110)
                        .shadow(color: Color.appTerracotta.opacity(0.3), radius: 20, x: 0, y: 8)

                    VStack(spacing: 2) {
                        Image(systemName: "house.fill")
                            .font(.system(size: 38, weight: .medium))
                            .foregroundColor(.white)
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                // App name
                VStack(spacing: 8) {
                    Text("Home Styler")
                        .font(.system(size: 36, weight: .heavy, design: .rounded))
                        .foregroundColor(.appText)
                        .opacity(titleOpacity)

                    Text("Plan your perfect interior")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.appTextSecondary)
                        .opacity(subtitleOpacity)
                }
            }
        }
        .onAppear { startAnimation() }
    }

    private func startAnimation() {
        // Circle expand
        withAnimation(.spring(response: 1.2, dampingFraction: 0.6).delay(0.1)) {
            circleScale = 1.0
        }

        // Logo pop in
        withAnimation(.spring(response: 0.6, dampingFraction: 0.65).delay(0.3)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }

        // Title fade in
        withAnimation(.easeOut(duration: 0.5).delay(0.7)) {
            titleOpacity = 1.0
        }

        // Subtitle fade in
        withAnimation(.easeOut(duration: 0.5).delay(0.95)) {
            subtitleOpacity = 1.0
        }

        // Particles float in
        withAnimation(.easeInOut(duration: 1.0).delay(0.5)) {
            particleOpacity = 0.7
            particle1Offset = CGSize(width: -80, height: -140)
            particle2Offset = CGSize(width: 100, height: -60)
            particle3Offset = CGSize(width: 60, height: 130)
        }

        // Particles animate continuously
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                particleOpacity = 0.3
            }
        }
    }

    private func particleColor(index: Int) -> Color {
        let colors: [Color] = [.appTerracotta, .appOlive, .appSand, .appDustyBlue,
                                .appTerracotta.opacity(0.5), .appOlive.opacity(0.5)]
        return colors[index % colors.count]
    }

    private func particleOffset(index: Int) -> CGSize {
        let offsets: [CGSize] = [
            CGSize(width: -120, height: -180),
            CGSize(width: 130, height: -120),
            CGSize(width: 80, height: 160),
            CGSize(width: -100, height: 140),
            CGSize(width: -50, height: -80),
            CGSize(width: 110, height: 40)
        ]
        return offsets[index % offsets.count]
    }
}

#Preview {
    SplashView()
}
