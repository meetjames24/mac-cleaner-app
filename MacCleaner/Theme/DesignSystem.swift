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
        Foundation.Scanner(string: hex).scanHexInt64(&int)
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
