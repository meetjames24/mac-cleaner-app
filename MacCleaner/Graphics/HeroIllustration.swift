import SwiftUI

struct HeroIllustration: View {
    var isScanning: Bool = false
    var isClean: Bool = false
    var scanProgress: Double = 0

    var body: some View {
        ZStack {
            // Ambient glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            (isClean ? Color.green : Color.blue).opacity(0.2),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: 120
                    )
                )
                .frame(width: 280, height: 280)
                .blur(radius: 30)
                .scaleEffect(isScanning ? 1.15 : 1.0)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isScanning)

            // Floating particles
            ForEach(0..<8, id: \.self) { i in
                HeroParticle(
                    index: i,
                    isActive: isScanning || isClean,
                    color: isClean ? .green : .blue
                )
            }

            // MacBook shape
            HeroMacBookShape(isClean: isClean)
                .frame(width: 160, height: 110)

            // Progress ring (during scan)
            if isScanning {
                Circle()
                    .trim(from: 0, to: scanProgress)
                    .stroke(
                        LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 180, height: 180)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.3), value: scanProgress)
            }

            // Clean sparkle burst
            if isClean {
                HeroSparkleStarburst()
                    .frame(width: 200, height: 200)
            }
        }
        .frame(width: 280, height: 280)
    }
}

// MARK: - MacBook Shape
struct HeroMacBookShape: View {
    var isClean: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Screen
                RoundedRectangle(cornerRadius: w * 0.05)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: isClean ? "065F46" : "1E293B"),
                                Color(hex: isClean ? "064E3B" : "0F172A")
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: w * 0.85, height: h * 0.65)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.05)
                            .strokeBorder(Color.white.opacity(0.15), lineWidth: 1.5)
                    )
                    .offset(y: -h * 0.12)

                // Shield/sparkle on screen
                Image(systemName: isClean ? "checkmark.shield.fill" : "sparkles")
                    .font(.system(size: w * 0.15, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: isClean ? [.green, .mint] : [.blue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .offset(y: -h * 0.12)

                // Base/keyboard
                Path { path in
                    path.move(to: CGPoint(x: w * 0.05, y: h * 0.58))
                    path.addLine(to: CGPoint(x: w * 0.95, y: h * 0.58))
                    path.addLine(to: CGPoint(x: w, y: h * 0.63))
                    path.addQuadCurve(
                        to: CGPoint(x: 0, y: h * 0.63),
                        control: CGPoint(x: w * 0.5, y: h * 0.66)
                    )
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "374151"), Color(hex: "1F2937")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                // Notch/indent
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: w * 0.12, height: h * 0.015)
                    .offset(y: h * 0.6)
            }
        }
    }
}

// MARK: - Hero Particle
struct HeroParticle: View {
    let index: Int
    let isActive: Bool
    let color: Color

    @State private var yOffset: CGFloat = 20
    @State private var opacity: Double = 0

    private let xPositions: [CGFloat] = [-60, -30, 0, 30, 60, -45, 15, 45]

    var body: some View {
        Circle()
            .fill(color.opacity(0.6))
            .frame(width: CGFloat.random(in: 3...6), height: CGFloat.random(in: 3...6))
            .offset(
                x: xPositions[index % 8],
                y: yOffset
            )
            .opacity(opacity)
            .onAppear {
                guard isActive else { return }
                startAnimation()
            }
            .onChange(of: isActive) {
                if isActive { startAnimation() }
            }
    }

    private func startAnimation() {
        let delay = Double(index) * 0.2
        yOffset = 20
        opacity = 0.8
        withAnimation(.easeOut(duration: 2).repeatForever(autoreverses: false).delay(delay)) {
            yOffset = -100
            opacity = 0
        }
    }
}

// MARK: - Hero Sparkle Starburst
struct HeroSparkleStarburst: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { i in
                Image(systemName: "sparkle")
                    .font(.system(size: 10))
                    .foregroundColor(.green.opacity(0.6))
                    .offset(
                        x: cos(Double(i) * .pi / 3) * 80 * Double(scale),
                        y: sin(Double(i) * .pi / 3) * 80 * Double(scale)
                    )
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.easeOut(duration: 1.5).delay(0.8)) {
                opacity = 0
            }
        }
    }
}
