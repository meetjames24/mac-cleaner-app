import SwiftUI

// MARK: - Category Icon Router
struct CategoryIcon: View {
    let category: CleanerCategory
    var size: CGFloat = 48
    var isAnimating: Bool = false

    var body: some View {
        ZStack {
            // Gradient background circle
            Circle()
                .fill(DesignSystem.CategoryColors.gradient(for: category))
                .frame(width: size, height: size)
                .opacity(0.15)

            Circle()
                .fill(DesignSystem.CategoryColors.gradient(for: category))
                .frame(width: size * 0.85, height: size * 0.85)
                .opacity(0.08)

            // Category-specific icon
            iconView
                .frame(width: size * 0.5, height: size * 0.5)

            // Scanning pulse
            if isAnimating {
                Circle()
                    .stroke(DesignSystem.CategoryColors.primaryColor(for: category).opacity(0.4), lineWidth: 2)
                    .frame(width: size, height: size)
                    .scaleEffect(isAnimating ? 1.3 : 1.0)
                    .opacity(isAnimating ? 0 : 0.8)
                    .animation(.easeOut(duration: 1.5).repeatForever(autoreverses: false), value: isAnimating)
            }
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private var iconView: some View {
        switch category {
        case .cache:
            CacheIconShape()
        case .downloads:
            DownloadsIconShape()
        case .trash:
            TrashIconShape()
        case .largeFiles:
            LargeFilesIconShape()
        case .duplicates:
            DuplicatesIconShape()
        case .unusedApps:
            UnusedAppsIconShape()
        case .mail:
            MailIconShape()
        case .browser:
            BrowserIconShape()
        }
    }
}

// MARK: - Cache Icon (Stacked Layers)
struct CacheIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Bottom layer
                RoundedRectangle(cornerRadius: w * 0.12)
                    .fill(Color(hex: "3B82F6").opacity(0.5))
                    .frame(width: w * 0.8, height: h * 0.2)
                    .offset(y: h * 0.25)

                // Middle layer
                RoundedRectangle(cornerRadius: w * 0.12)
                    .fill(Color(hex: "3B82F6").opacity(0.7))
                    .frame(width: w * 0.85, height: h * 0.2)
                    .offset(y: h * 0.05)

                // Top layer
                RoundedRectangle(cornerRadius: w * 0.12)
                    .fill(LinearGradient(colors: [Color(hex: "3B82F6"), Color(hex: "06B6D4")], startPoint: .leading, endPoint: .trailing))
                    .frame(width: w * 0.9, height: h * 0.2)
                    .offset(y: -h * 0.15)
            }
            .frame(width: w, height: h)
        }
    }
}

// MARK: - Downloads Icon (Arrow Down)
struct DownloadsIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Path { path in
                    let centerX = w / 2
                    path.move(to: CGPoint(x: centerX, y: h * 0.05))
                    path.addLine(to: CGPoint(x: centerX, y: h * 0.6))
                    path.move(to: CGPoint(x: w * 0.25, y: h * 0.4))
                    path.addLine(to: CGPoint(x: centerX, y: h * 0.65))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.4))
                }
                .stroke(
                    LinearGradient(colors: [Color(hex: "10B981"), Color(hex: "34D399")], startPoint: .top, endPoint: .bottom),
                    style: StrokeStyle(lineWidth: w * 0.1, lineCap: .round, lineJoin: .round)
                )

                Path { path in
                    path.move(to: CGPoint(x: w * 0.15, y: h * 0.85))
                    path.addLine(to: CGPoint(x: w * 0.85, y: h * 0.85))
                }
                .stroke(Color(hex: "10B981"), style: StrokeStyle(lineWidth: w * 0.1, lineCap: .round))
            }
        }
    }
}

// MARK: - Trash Icon (Stylized Bin)
struct TrashIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: w * 0.18, y: h * 0.3))
                    path.addLine(to: CGPoint(x: w * 0.25, y: h * 0.9))
                    path.addQuadCurve(to: CGPoint(x: w * 0.75, y: h * 0.9), control: CGPoint(x: w * 0.5, y: h * 0.95))
                    path.addLine(to: CGPoint(x: w * 0.82, y: h * 0.3))
                }
                .fill(LinearGradient(colors: [Color(hex: "6B7280"), Color(hex: "EF4444").opacity(0.8)], startPoint: .top, endPoint: .bottom))

                RoundedRectangle(cornerRadius: w * 0.05)
                    .fill(Color(hex: "EF4444"))
                    .frame(width: w * 0.8, height: h * 0.08)
                    .offset(y: -h * 0.22)

                RoundedRectangle(cornerRadius: w * 0.05)
                    .fill(Color(hex: "EF4444"))
                    .frame(width: w * 0.3, height: h * 0.06)
                    .offset(y: -h * 0.3)

                ForEach(0..<3, id: \.self) { i in
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: w * 0.04, height: h * 0.35)
                        .offset(x: CGFloat(i - 1) * w * 0.18, y: h * 0.1)
                }
            }
        }
    }
}

// MARK: - Large Files Icon (Document with Magnifier)
struct LargeFilesIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: w * 0.15, y: 0))
                    path.addLine(to: CGPoint(x: w * 0.6, y: 0))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.15))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h))
                    path.addLine(to: CGPoint(x: w * 0.15, y: h))
                    path.closeSubpath()
                }
                .fill(LinearGradient(colors: [Color(hex: "F59E0B"), Color(hex: "F97316")], startPoint: .topLeading, endPoint: .bottomTrailing))

                Path { path in
                    path.move(to: CGPoint(x: w * 0.6, y: 0))
                    path.addLine(to: CGPoint(x: w * 0.6, y: h * 0.15))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.15))
                    path.closeSubpath()
                }
                .fill(Color(hex: "F59E0B").opacity(0.5))

                ForEach(0..<3, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.white.opacity(0.4))
                        .frame(width: w * 0.35, height: h * 0.04)
                        .offset(x: -w * 0.05, y: h * 0.25 + CGFloat(i) * h * 0.12)
                }

                Circle()
                    .stroke(Color.white, lineWidth: w * 0.07)
                    .frame(width: w * 0.3, height: w * 0.3)
                    .offset(x: w * 0.2, y: h * 0.25)

                Rectangle()
                    .fill(Color.white)
                    .frame(width: w * 0.07, height: h * 0.15)
                    .rotationEffect(.degrees(45))
                    .offset(x: w * 0.35, y: h * 0.45)
            }
        }
    }
}

// MARK: - Duplicates Icon (Overlapping Documents)
struct DuplicatesIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                RoundedRectangle(cornerRadius: w * 0.1)
                    .fill(Color(hex: "8B5CF6").opacity(0.5))
                    .frame(width: w * 0.65, height: h * 0.8)
                    .offset(x: w * 0.1, y: -h * 0.05)

                RoundedRectangle(cornerRadius: w * 0.1)
                    .fill(LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "A78BFA")], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: w * 0.65, height: h * 0.8)
                    .offset(x: -w * 0.1, y: h * 0.05)

                VStack(spacing: h * 0.06) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.9))
                        .frame(width: w * 0.25, height: h * 0.06)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.9))
                        .frame(width: w * 0.25, height: h * 0.06)
                }
            }
        }
    }
}

// MARK: - Unused Apps Icon (Grid with Clock)
struct UnusedAppsIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                let gridSize = w * 0.28
                let spacing = w * 0.08
                ForEach(0..<4, id: \.self) { i in
                    RoundedRectangle(cornerRadius: w * 0.06)
                        .fill(Color(hex: "78716C").opacity(Double(4 - i) * 0.2 + 0.1))
                        .frame(width: gridSize, height: gridSize)
                        .offset(
                            x: CGFloat(i % 2 == 0 ? -1 : 1) * (gridSize / 2 + spacing / 2),
                            y: CGFloat(i < 2 ? -1 : 1) * (gridSize / 2 + spacing / 2)
                        )
                }

                Circle()
                    .fill(Color(hex: "A8A29E"))
                    .frame(width: w * 0.35, height: w * 0.35)
                    .offset(x: w * 0.2, y: h * 0.2)

                Path { path in
                    let cx = w * 0.7
                    let cy = h * 0.7
                    path.move(to: CGPoint(x: cx, y: cy))
                    path.addLine(to: CGPoint(x: cx, y: cy - h * 0.1))
                    path.move(to: CGPoint(x: cx, y: cy))
                    path.addLine(to: CGPoint(x: cx + w * 0.08, y: cy))
                }
                .stroke(Color.white, style: StrokeStyle(lineWidth: w * 0.06, lineCap: .round))
            }
        }
    }
}

// MARK: - Mail Icon (Envelope)
struct MailIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                RoundedRectangle(cornerRadius: w * 0.08)
                    .fill(LinearGradient(colors: [Color(hex: "3B82F6"), Color(hex: "6366F1")], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: w, height: h * 0.7)
                    .offset(y: h * 0.1)

                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.15))
                    path.addLine(to: CGPoint(x: w / 2, y: h * 0.5))
                    path.addLine(to: CGPoint(x: w, y: h * 0.15))
                }
                .fill(Color(hex: "6366F1").opacity(0.7))

                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: w * 0.25, height: w * 0.25)

                    Image(systemName: "paperclip")
                        .font(.system(size: w * 0.12, weight: .bold))
                        .foregroundColor(Color(hex: "6366F1"))
                }
                .offset(x: w * 0.3, y: -h * 0.2)
            }
        }
    }
}

// MARK: - Browser Icon (Globe with Data)
struct BrowserIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let radius = min(w, h) * 0.42

            ZStack {
                Circle()
                    .stroke(
                        LinearGradient(colors: [Color(hex: "14B8A6"), Color(hex: "2DD4BF")], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: w * 0.06
                    )
                    .frame(width: radius * 2, height: radius * 2)

                Path { path in
                    path.move(to: CGPoint(x: center.x - radius, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + radius, y: center.y))
                }
                .stroke(Color(hex: "14B8A6"), lineWidth: w * 0.04)

                Ellipse()
                    .stroke(Color(hex: "14B8A6"), lineWidth: w * 0.04)
                    .frame(width: radius, height: radius * 2)

                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color(hex: "2DD4BF"))
                        .frame(width: w * 0.08, height: w * 0.08)
                        .offset(
                            x: cos(Double(i) * 2.1) * Double(radius * 0.7),
                            y: sin(Double(i) * 2.1) * Double(radius * 0.7)
                        )
                }
            }
        }
    }
}
