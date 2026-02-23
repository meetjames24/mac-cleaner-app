# Premium UI Overhaul Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Transform Mac Cleaner Pro into a premium, polished product with custom SwiftUI-drawn graphics, smart recommendations, scan history, and responsive layout.

**Architecture:** Extend existing MVVM with new Graphics/ and Theme/ layers. Add CleaningHistoryService and RecommendationEngine services. All graphics are pure SwiftUI (Path, Shape, Canvas) - no external image assets.

**Tech Stack:** SwiftUI, Combine, UserDefaults (persistence), Swift Concurrency (async/await)

---

### Task 1: Design System Foundation

**Files:**
- Create: `MacCleaner/Theme/DesignSystem.swift`

**Step 1: Create the DesignSystem file**

Create `MacCleaner/Theme/DesignSystem.swift` with centralized design tokens:

```swift
import SwiftUI

struct DesignSystem {
    // MARK: - Category Colors
    struct CategoryColors {
        static func gradient(for category: CleanerCategory) -> LinearGradient {
            switch category {
            case .cache:
                return LinearGradient(colors: [Color(hex: "3B82F6"), Color(hex: "06B6D4")], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .downloads:
                return LinearGradient(colors: [Color(hex: "10B981"), Color(hex: "34D399")], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .trash:
                return LinearGradient(colors: [Color(hex: "6B7280"), Color(hex: "EF4444")], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .largeFiles:
                return LinearGradient(colors: [Color(hex: "F59E0B"), Color(hex: "F97316")], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .duplicates:
                return LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "A78BFA")], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .unusedApps:
                return LinearGradient(colors: [Color(hex: "78716C"), Color(hex: "A8A29E")], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .mail:
                return LinearGradient(colors: [Color(hex: "3B82F6"), Color(hex: "6366F1")], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .browser:
                return LinearGradient(colors: [Color(hex: "14B8A6"), Color(hex: "2DD4BF")], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }

        static func primaryColor(for category: CleanerCategory) -> Color {
            switch category {
            case .cache: return Color(hex: "3B82F6")
            case .downloads: return Color(hex: "10B981")
            case .trash: return Color(hex: "EF4444")
            case .largeFiles: return Color(hex: "F59E0B")
            case .duplicates: return Color(hex: "8B5CF6")
            case .unusedApps: return Color(hex: "78716C")
            case .mail: return Color(hex: "6366F1")
            case .browser: return Color(hex: "14B8A6")
            }
        }
    }

    // MARK: - Spacing
    struct Spacing {
        static let xxxs: CGFloat = 2
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius
    struct Radius {
        static let small: CGFloat = 6
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xl: CGFloat = 20
    }

    // MARK: - Shadows
    struct Shadows {
        static func card() -> some View {
            Color.clear
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        }

        static func button(color: Color = .blue) -> some View {
            Color.clear
                .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Modifiers
struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = DesignSystem.Radius.large

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = DesignSystem.Radius.large) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }
}
```

**Step 2: Add file to Xcode project**

The file needs to be in the project. Since the project uses Xcode file references, ensure the file is at:
`MacCleaner/Theme/DesignSystem.swift`

**Step 3: Build to verify**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 4: Commit**

```bash
git add MacCleaner/Theme/DesignSystem.swift
git commit -m "feat: add DesignSystem with centralized design tokens"
```

---

### Task 2: Custom Category Icons

**Files:**
- Create: `MacCleaner/Graphics/CategoryIcons.swift`

**Step 1: Create all 8 custom category icons**

Create `MacCleaner/Graphics/CategoryIcons.swift` with custom SwiftUI-drawn icons for each category. Each icon is a reusable View that takes a `size` parameter and uses Path/Shape drawing:

```swift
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

// MARK: - Downloads Icon (Arrow on Cloud)
struct DownloadsIconShape: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Arrow pointing down
                Path { path in
                    let centerX = w / 2
                    // Shaft
                    path.move(to: CGPoint(x: centerX, y: h * 0.05))
                    path.addLine(to: CGPoint(x: centerX, y: h * 0.6))
                    // Arrow head
                    path.move(to: CGPoint(x: w * 0.25, y: h * 0.4))
                    path.addLine(to: CGPoint(x: centerX, y: h * 0.65))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.4))
                }
                .stroke(
                    LinearGradient(colors: [Color(hex: "10B981"), Color(hex: "34D399")], startPoint: .top, endPoint: .bottom),
                    style: StrokeStyle(lineWidth: w * 0.1, lineCap: .round, lineJoin: .round)
                )

                // Base line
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
                // Can body
                Path { path in
                    path.move(to: CGPoint(x: w * 0.18, y: h * 0.3))
                    path.addLine(to: CGPoint(x: w * 0.25, y: h * 0.9))
                    path.addQuadCurve(to: CGPoint(x: w * 0.75, y: h * 0.9), control: CGPoint(x: w * 0.5, y: h * 0.95))
                    path.addLine(to: CGPoint(x: w * 0.82, y: h * 0.3))
                }
                .fill(LinearGradient(colors: [Color(hex: "6B7280"), Color(hex: "EF4444").opacity(0.8)], startPoint: .top, endPoint: .bottom))

                // Lid
                RoundedRectangle(cornerRadius: w * 0.05)
                    .fill(Color(hex: "EF4444"))
                    .frame(width: w * 0.8, height: h * 0.08)
                    .offset(y: -h * 0.22)

                // Handle
                RoundedRectangle(cornerRadius: w * 0.05)
                    .fill(Color(hex: "EF4444"))
                    .frame(width: w * 0.3, height: h * 0.06)
                    .offset(y: -h * 0.3)

                // Lines on can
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
                // Document
                Path { path in
                    path.move(to: CGPoint(x: w * 0.15, y: 0))
                    path.addLine(to: CGPoint(x: w * 0.6, y: 0))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.15))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h))
                    path.addLine(to: CGPoint(x: w * 0.15, y: h))
                    path.closeSubpath()
                }
                .fill(LinearGradient(colors: [Color(hex: "F59E0B"), Color(hex: "F97316")], startPoint: .topLeading, endPoint: .bottomTrailing))

                // Corner fold
                Path { path in
                    path.move(to: CGPoint(x: w * 0.6, y: 0))
                    path.addLine(to: CGPoint(x: w * 0.6, y: h * 0.15))
                    path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.15))
                    path.closeSubpath()
                }
                .fill(Color(hex: "F59E0B").opacity(0.5))

                // Lines on document
                ForEach(0..<3, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.white.opacity(0.4))
                        .frame(width: w * 0.35, height: h * 0.04)
                        .offset(x: -w * 0.05, y: h * 0.25 + CGFloat(i) * h * 0.12)
                }

                // Magnifier circle
                Circle()
                    .stroke(Color.white, lineWidth: w * 0.07)
                    .frame(width: w * 0.3, height: w * 0.3)
                    .offset(x: w * 0.2, y: h * 0.25)

                // Magnifier handle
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
                // Back document
                RoundedRectangle(cornerRadius: w * 0.1)
                    .fill(Color(hex: "8B5CF6").opacity(0.5))
                    .frame(width: w * 0.65, height: h * 0.8)
                    .offset(x: w * 0.1, y: -h * 0.05)

                // Front document
                RoundedRectangle(cornerRadius: w * 0.1)
                    .fill(LinearGradient(colors: [Color(hex: "8B5CF6"), Color(hex: "A78BFA")], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: w * 0.65, height: h * 0.8)
                    .offset(x: -w * 0.1, y: h * 0.05)

                // Equals sign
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
                // App grid (2x2)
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

                // Clock overlay
                Circle()
                    .fill(Color(hex: "A8A29E"))
                    .frame(width: w * 0.35, height: w * 0.35)
                    .offset(x: w * 0.2, y: h * 0.2)

                // Clock hands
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
                // Envelope body
                RoundedRectangle(cornerRadius: w * 0.08)
                    .fill(LinearGradient(colors: [Color(hex: "3B82F6"), Color(hex: "6366F1")], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: w, height: h * 0.7)
                    .offset(y: h * 0.1)

                // Envelope flap
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.15))
                    path.addLine(to: CGPoint(x: w / 2, y: h * 0.5))
                    path.addLine(to: CGPoint(x: w, y: h * 0.15))
                }
                .fill(Color(hex: "6366F1").opacity(0.7))

                // Attachment icon floating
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
                // Globe outline
                Circle()
                    .stroke(
                        LinearGradient(colors: [Color(hex: "14B8A6"), Color(hex: "2DD4BF")], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: w * 0.06
                    )
                    .frame(width: radius * 2, height: radius * 2)

                // Horizontal line
                Path { path in
                    path.move(to: CGPoint(x: center.x - radius, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + radius, y: center.y))
                }
                .stroke(Color(hex: "14B8A6"), lineWidth: w * 0.04)

                // Vertical ellipse
                Ellipse()
                    .stroke(Color(hex: "14B8A6"), lineWidth: w * 0.04)
                    .frame(width: radius, height: radius * 2)

                // Data particles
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
```

**Step 2: Build to verify icons compile**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 3: Commit**

```bash
git add MacCleaner/Graphics/CategoryIcons.swift
git commit -m "feat: add custom SwiftUI-drawn category icons for all 8 categories"
```

---

### Task 3: Hero Illustration & App Logo

**Files:**
- Create: `MacCleaner/Graphics/HeroIllustration.swift`
- Create: `MacCleaner/Graphics/AppLogo.swift`

**Step 1: Create the Hero Illustration**

Create `MacCleaner/Graphics/HeroIllustration.swift` - a stylized MacBook outline with animated particles:

```swift
import SwiftUI

struct HeroIllustration: View {
    var isScanning: Bool = false
    var isClean: Bool = false
    var scanProgress: Double = 0

    @State private var particlePhase: CGFloat = 0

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
                SparkleParticle(
                    index: i,
                    isActive: isScanning || isClean,
                    color: isClean ? .green : .blue
                )
            }

            // MacBook shape
            MacBookShape(isClean: isClean)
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
                SparkleStarburst()
                    .frame(width: 200, height: 200)
            }
        }
        .frame(width: 280, height: 280)
    }
}

// MARK: - MacBook Shape
struct MacBookShape: View {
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

// MARK: - Sparkle Particle
struct SparkleParticle: View {
    let index: Int
    let isActive: Bool
    let color: Color

    @State private var yOffset: CGFloat = 0
    @State private var opacity: Double = 0

    var body: some View {
        Circle()
            .fill(color.opacity(0.6))
            .frame(width: CGFloat.random(in: 3...6), height: CGFloat.random(in: 3...6))
            .offset(
                x: CGFloat([-60, -30, 0, 30, 60, -45, 15, 45][index % 8]),
                y: yOffset
            )
            .opacity(opacity)
            .onAppear {
                guard isActive else { return }
                animate()
            }
            .onChange(of: isActive) {
                if isActive { animate() }
            }
    }

    private func animate() {
        let delay = Double(index) * 0.2
        withAnimation(.easeOut(duration: 2).repeatForever(autoreverses: false).delay(delay)) {
            yOffset = -100
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            yOffset = 20
            opacity = 0.8
        }
    }
}

// MARK: - Sparkle Starburst
struct SparkleStarburst: View {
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
```

**Step 2: Create the App Logo**

Create `MacCleaner/Graphics/AppLogo.swift`:

```swift
import SwiftUI

struct AppLogo: View {
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            // Rounded square background
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "3B82F6"), Color(hex: "06B6D4")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: Color(hex: "3B82F6").opacity(0.3), radius: size * 0.15, x: 0, y: size * 0.08)

            // Shield shape
            Path { path in
                let w = size * 0.5
                let h = size * 0.55
                let cx = size / 2
                let cy = size / 2

                path.move(to: CGPoint(x: cx, y: cy - h / 2))
                path.addQuadCurve(
                    to: CGPoint(x: cx + w / 2, y: cy - h * 0.25),
                    control: CGPoint(x: cx + w * 0.3, y: cy - h / 2)
                )
                path.addLine(to: CGPoint(x: cx + w * 0.4, y: cy + h * 0.1))
                path.addQuadCurve(
                    to: CGPoint(x: cx, y: cy + h / 2),
                    control: CGPoint(x: cx + w * 0.2, y: cy + h * 0.35)
                )
                path.addQuadCurve(
                    to: CGPoint(x: cx - w * 0.4, y: cy + h * 0.1),
                    control: CGPoint(x: cx - w * 0.2, y: cy + h * 0.35)
                )
                path.addLine(to: CGPoint(x: cx - w / 2, y: cy - h * 0.25))
                path.addQuadCurve(
                    to: CGPoint(x: cx, y: cy - h / 2),
                    control: CGPoint(x: cx - w * 0.3, y: cy - h / 2)
                )
            }
            .fill(Color.white.opacity(0.9))

            // Sparkle inside shield
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.22, weight: .bold))
                .foregroundColor(Color(hex: "3B82F6"))
                .offset(y: size * 0.02)
        }
    }
}
```

**Step 3: Build to verify**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 4: Commit**

```bash
git add MacCleaner/Graphics/HeroIllustration.swift MacCleaner/Graphics/AppLogo.swift
git commit -m "feat: add hero illustration and app logo SwiftUI graphics"
```

---

### Task 4: Data Models for History & Recommendations

**Files:**
- Create: `MacCleaner/Models/CleaningRecord.swift`
- Create: `MacCleaner/Models/Recommendation.swift`

**Step 1: Create CleaningRecord model**

Create `MacCleaner/Models/CleaningRecord.swift`:

```swift
import Foundation

struct CleaningRecord: Codable, Identifiable {
    let id: UUID
    let date: Date
    let totalCleaned: Int64
    let categorySizes: [String: Int64] // Using String keys for Codable (CleanerCategory.rawValue)

    init(id: UUID = UUID(), date: Date = Date(), totalCleaned: Int64, categorySizes: [CleanerCategory: Int64]) {
        self.id = id
        self.date = date
        self.totalCleaned = totalCleaned
        self.categorySizes = Dictionary(uniqueKeysWithValues: categorySizes.map { ($0.key.rawValue, $0.value) })
    }
}
```

**Step 2: Create Recommendation model**

Create `MacCleaner/Models/Recommendation.swift`:

```swift
import Foundation

struct Recommendation: Identifiable {
    let id = UUID()
    let category: CleanerCategory
    let message: String
    let actionLabel: String
    let impactSize: Int64
}
```

**Step 3: Commit**

```bash
git add MacCleaner/Models/CleaningRecord.swift MacCleaner/Models/Recommendation.swift
git commit -m "feat: add CleaningRecord and Recommendation data models"
```

---

### Task 5: CleaningHistory & Recommendation Services

**Files:**
- Create: `MacCleaner/Services/CleaningHistoryService.swift`
- Create: `MacCleaner/Services/RecommendationEngine.swift`

**Step 1: Create CleaningHistoryService**

Create `MacCleaner/Services/CleaningHistoryService.swift`:

```swift
import Foundation

class CleaningHistoryService {
    static let shared = CleaningHistoryService()
    private let key = "cleaningHistory"
    private let maxRecords = 30

    private init() {}

    var records: [CleaningRecord] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([CleaningRecord].self, from: data) else {
            return []
        }
        return decoded.sorted { $0.date > $1.date }
    }

    func addRecord(_ record: CleaningRecord) {
        var current = records
        current.insert(record, at: 0)
        if current.count > maxRecords {
            current = Array(current.prefix(maxRecords))
        }
        if let data = try? JSONEncoder().encode(current) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    var recentRecords: [CleaningRecord] {
        Array(records.prefix(7))
    }

    var totalCleanedThisMonth: Int64 {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        return records
            .filter { $0.date >= startOfMonth }
            .reduce(0) { $0 + $1.totalCleaned }
    }

    var totalCleanedAllTime: Int64 {
        records.reduce(0) { $0 + $1.totalCleaned }
    }
}
```

**Step 2: Create RecommendationEngine**

Create `MacCleaner/Services/RecommendationEngine.swift`:

```swift
import Foundation

struct RecommendationEngine {
    static func generate(from scanResults: [CleanerCategory: ScanResult]) -> [Recommendation] {
        var recommendations: [Recommendation] = []

        for (category, result) in scanResults {
            guard result.totalSize > 0 else { continue }

            let message: String
            let actionLabel: String

            switch category {
            case .downloads:
                message = "\(FileSizeFormatter.format(result.totalSize)) of old downloads (30+ days)"
                actionLabel = "Review"
            case .trash:
                message = "Your trash has \(FileSizeFormatter.format(result.totalSize))"
                actionLabel = "Empty"
            case .cache:
                message = "\(FileSizeFormatter.format(result.totalSize)) of expired caches"
                actionLabel = "Clear"
            case .largeFiles:
                message = "\(result.items.count) large files using \(FileSizeFormatter.format(result.totalSize))"
                actionLabel = "Review"
            case .unusedApps:
                let appCount = result.items.count
                message = "\(appCount) unused app\(appCount == 1 ? "" : "s") taking \(FileSizeFormatter.format(result.totalSize))"
                actionLabel = "Check"
            case .duplicates:
                message = "\(result.items.count) duplicate files found (\(FileSizeFormatter.format(result.totalSize)))"
                actionLabel = "Review"
            case .mail:
                message = "\(FileSizeFormatter.format(result.totalSize)) of mail attachments"
                actionLabel = "Review"
            case .browser:
                message = "\(FileSizeFormatter.format(result.totalSize)) of browser caches"
                actionLabel = "Clear"
            }

            recommendations.append(Recommendation(
                category: category,
                message: message,
                actionLabel: actionLabel,
                impactSize: result.totalSize
            ))
        }

        return recommendations
            .sorted { $0.impactSize > $1.impactSize }
            .prefix(3)
            .map { $0 }
    }
}
```

**Step 3: Commit**

```bash
git add MacCleaner/Services/CleaningHistoryService.swift MacCleaner/Services/RecommendationEngine.swift
git commit -m "feat: add cleaning history persistence and recommendation engine"
```

---

### Task 6: Update CleanerViewModel

**Files:**
- Modify: `MacCleaner/ViewModels/CleanerViewModel.swift`

**Step 1: Add history recording and recommendations**

Add new published properties after line 15:

```swift
@Published var recommendations: [Recommendation] = []
@Published var cleaningHistory: [CleaningRecord] = []
```

In `startScan()`, after `isScanning = false` (line 128), add:

```swift
recommendations = RecommendationEngine.generate(from: scanResults)
```

In `cleanSelected()`, after `lastCleanedSize = cleanedAmount` (line 164), add history recording:

```swift
if cleanedAmount > 0 {
    var categorySizes: [CleanerCategory: Int64] = [:]
    for cat in categoriesToClean {
        if let size = selectedSizes[cat], size > 0 {
            categorySizes[cat] = size
        }
    }
    let record = CleaningRecord(totalCleaned: cleanedAmount, categorySizes: categorySizes)
    CleaningHistoryService.shared.addRecord(record)
    cleaningHistory = CleaningHistoryService.shared.recentRecords
}
```

Add an init to load history:

```swift
init() {
    cleaningHistory = CleaningHistoryService.shared.recentRecords
}
```

**Step 2: Build to verify**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 3: Commit**

```bash
git add MacCleaner/ViewModels/CleanerViewModel.swift
git commit -m "feat: integrate history recording and recommendations into ViewModel"
```

---

### Task 7: Redesign DashboardView

**Files:**
- Modify: `MacCleaner/Views/DashboardView.swift`

**Step 1: Replace the entire DashboardView with premium redesign**

This is the largest change. Replace `DashboardView.swift` entirely with:

1. **New HeroSection**: Uses `HeroIllustration` instead of plain circle/number
2. **SmartRecommendationsBar**: Horizontal scrolling recommendation cards
3. **ScanHistoryWidget**: Mini bar chart with cleaning history
4. **Redesigned CategoryCard**: Uses `CategoryIcon` instead of SF Symbols, with hover effects
5. **Redesigned DiskUsageBar**: Same logic, uses design tokens

Key changes to existing components:
- `HeroSection`: Replace the ambient glow `Circle()` with `HeroIllustration(isScanning:isClean:scanProgress:)`. Keep the same state machine but integrate with the new illustration.
- `CategoryCard`: Replace `Image(systemName: category.iconName)` with `CategoryIcon(category: category, size: 48)`. Add hover state with `@State private var isHovered = false` and `.onHover { isHovered = $0 }`.
- Add `SmartRecommendationsBar` between hero and disk usage.
- Add `ScanHistoryWidget` between disk usage and category grid.
- Use `.glassCard()` modifier from DesignSystem instead of inline `.background(RoundedRectangle...)`.

The DashboardView body layout becomes:

```
ScrollView {
    VStack(spacing: 32) {
        HeroSection(...)         // redesigned with HeroIllustration
        SmartRecommendationsBar  // NEW
        DiskUsageBar(...)        // updated styling
        ScanHistoryWidget        // NEW
        CategoryGrid(...)        // redesigned with CategoryIcon
    }
}
```

**Step 2: Build and fix any issues**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -30`
Expected: BUILD SUCCEEDED

**Step 3: Commit**

```bash
git add MacCleaner/Views/DashboardView.swift
git commit -m "feat: premium dashboard redesign with hero illustration, recommendations, and history"
```

---

### Task 8: Redesign MainView (Sidebar)

**Files:**
- Modify: `MacCleaner/Views/MainView.swift`

**Step 1: Update sidebar with custom logo and category icons**

Changes to make:
1. Replace the app header gradient rectangle + sparkles SF Symbol (lines 68-82) with `AppLogo(size: 36)`
2. Replace `SidebarItem` to use `CategoryIcon(category:size:16)` instead of `Image(systemName: category.iconName)`
3. Add size badge pills next to each category showing scan result size
4. Add animated left-edge highlight bar for selected category
5. Add `GeometryReader` to detect window width for responsive sidebar collapse

**Step 2: Build and verify**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 3: Commit**

```bash
git add MacCleaner/Views/MainView.swift
git commit -m "feat: redesign sidebar with custom logo, category icons, and size badges"
```

---

### Task 9: Redesign ScanResultsView

**Files:**
- Modify: `MacCleaner/Views/ScanResultsView.swift`

**Step 1: Update category header and item rows**

Changes:
1. `CategoryHeader`: Replace `Image(systemName:)` with `CategoryIcon(category:size:44)` (lines 105-125)
2. `CleanableItemRow`: Add alternating row backgrounds, color-coded file sizes (green <100MB, orange <1GB, red >1GB), icon-only Finder button with tooltip
3. Bottom action bar: Use `.glassCard()` modifier, add animated selection count
4. Add safety warning banner view that appears for system-critical categories

**Step 2: Build and verify**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 3: Commit**

```bash
git add MacCleaner/Views/ScanResultsView.swift
git commit -m "feat: redesign scan results with premium styling, color-coded sizes, and safety warnings"
```

---

### Task 10: Polish SuccessView & Settings

**Files:**
- Modify: `MacCleaner/Views/SuccessView.swift`
- Modify: `MacCleaner/Views/SettingsView.swift`

**Step 1: Enhance SuccessView**

- Use design system colors and spacing
- Add the total recovered all-time stat from CleaningHistoryService
- Improve confetti with category-colored pieces

**Step 2: Polish SettingsView**

- Use `.glassCard()` modifier
- Use design system spacing constants
- Add subtle category icon next to Duplicate Detection toggle

**Step 3: Build and verify**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 4: Commit**

```bash
git add MacCleaner/Views/SuccessView.swift MacCleaner/Views/SettingsView.swift
git commit -m "feat: polish success and settings views with design system"
```

---

### Task 11: Responsive Layout

**Files:**
- Modify: `MacCleaner/Views/MainView.swift`
- Modify: `MacCleaner/Views/DashboardView.swift`

**Step 1: Add window size awareness**

In `MainView`:
- Wrap in `GeometryReader` to detect width
- When width < 900, collapse sidebar to icon-only mode (show only `CategoryIcon` without text)
- Set minimum window frame: `.frame(minWidth: 800, minHeight: 500)`

In `DashboardView`:
- Make category grid columns adapt: use `GridItem(.adaptive(minimum: width > 700 ? 140 : 100))`
- Scale hero illustration size based on available height
- Ensure all `.frame(maxWidth: 600)` constraints don't fight with small windows

**Step 2: Build and verify at different window sizes**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" build 2>&1 | tail -20`
Expected: BUILD SUCCEEDED

**Step 3: Commit**

```bash
git add MacCleaner/Views/MainView.swift MacCleaner/Views/DashboardView.swift
git commit -m "feat: add responsive layout with sidebar collapse and adaptive grid"
```

---

### Task 12: Add New Files to Xcode Project

**Files:**
- Modify: `Mac Cleaner App.xcodeproj/project.pbxproj`

**Step 1: Ensure all new files are in the Xcode project**

All new files need file references and build phase entries in the project file:
- `MacCleaner/Theme/DesignSystem.swift`
- `MacCleaner/Graphics/CategoryIcons.swift`
- `MacCleaner/Graphics/HeroIllustration.swift`
- `MacCleaner/Graphics/AppLogo.swift`
- `MacCleaner/Models/CleaningRecord.swift`
- `MacCleaner/Models/Recommendation.swift`
- `MacCleaner/Services/CleaningHistoryService.swift`
- `MacCleaner/Services/RecommendationEngine.swift`

Use `xcodebuild` or manually add references. If using folder references, the files should be picked up automatically. If not, add PBXFileReference and PBXBuildFile entries.

**Step 2: Full clean build**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" clean build 2>&1 | tail -30`
Expected: BUILD SUCCEEDED with zero warnings

**Step 3: Commit**

```bash
git add "Mac Cleaner App.xcodeproj/project.pbxproj"
git commit -m "chore: add all new files to Xcode project"
```

---

### Task 13: Final Integration Test & Polish

**Step 1: Full build**

Run: `xcodebuild -project "Mac Cleaner App.xcodeproj" -scheme "Mac Cleaner App" clean build 2>&1 | tail -30`
Expected: BUILD SUCCEEDED

**Step 2: Review all changes**

Run: `git diff --stat HEAD~12` to verify all expected files were changed/created.

**Step 3: Final commit**

```bash
git add -A
git commit -m "feat: complete premium UI overhaul with custom graphics, recommendations, and history"
```
