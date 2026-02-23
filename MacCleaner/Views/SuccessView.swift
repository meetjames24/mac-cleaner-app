import SwiftUI

struct SuccessView: View {
    let cleanedSize: Int64
    let onDone: () -> Void

    @State private var appear = false
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.xl) {
            ZStack {
                // Background glow
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 200, height: 200)
                    .blur(radius: 40)
                    .scaleEffect(appear ? 1.2 : 0.8)

                // Animated checkmark
                ZStack {
                    Circle()
                        .strokeBorder(Color.green.opacity(0.2), lineWidth: 4)
                        .frame(width: 100, height: 100)

                    Image(systemName: "checkmark")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(.green)
                        .scaleEffect(scale)
                        .opacity(opacity)
                }
            }

            VStack(spacing: DesignSystem.Spacing.sm) {
                Text("Your Mac is Lighter!")
                    .font(.system(size: 32, weight: .bold))

                Text("You just recovered \(FileSizeFormatter.format(cleanedSize)) of space.")
                    .font(.system(size: 18))
                    .foregroundColor(.secondary)

                Text("Total recovered all-time: \(FileSizeFormatter.format(CleaningHistoryService.shared.totalCleanedAllTime))")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary.opacity(0.7))
            }
            .offset(y: appear ? 0 : 20)
            .opacity(opacity)

            Button(action: onDone) {
                Text("Awesome")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: DesignSystem.Radius.medium)
                            .fill(Color.blue)
                            .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    )
            }
            .buttonStyle(.plain)
            .padding(.top, DesignSystem.Spacing.lg)
            .scaleEffect(appear ? 1 : 0.9)
            .opacity(opacity)
        }
        .padding(DesignSystem.Spacing.xxl)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                appear = true
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

// Minimal Confetti effect
struct ConfettiView: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(0..<30) { i in
                ConfettiPiece()
                    .offset(x: animate ? CGFloat.random(in: -400...400) : 0,
                            y: animate ? CGFloat.random(in: -400...400) : 0)
                    .rotationEffect(.degrees(animate ? Double.random(in: 0...360) : 0))
                    .opacity(animate ? 0 : 1)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) {
                animate = true
            }
        }
    }
}

struct ConfettiPiece: View {
    let color = [Color.blue, Color.cyan, Color.purple, Color.green].randomElement()!
    let size = CGFloat.random(in: 5...12)

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: size, height: size)
    }
}
