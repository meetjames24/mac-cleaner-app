import SwiftUI

struct AppLogo: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            // Gradient background circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "3B82F6"), Color(hex: "06B6D4")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: Color(hex: "3B82F6").opacity(0.3), radius: size * 0.2, x: 0, y: size * 0.1)

            // Shield shape
            ShieldShape()
                .fill(.white)
                .frame(width: size * 0.55, height: size * 0.6)

            // Checkmark
            Image(systemName: "checkmark")
                .font(.system(size: size * 0.35, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "3B82F6"), Color(hex: "06B6D4")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

struct ShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        let width = rect.width
        let height = rect.height

        path.move(to: CGPoint(x: width * 0.5, y: 0))
        path.addCurve(
            to: CGPoint(x: width, y: height * 0.3),
            control1: CGPoint(x: width * 0.8, y: 0),
            control2: CGPoint(x: width, y: height * 0.15)
        )
        path.addLine(to: CGPoint(x: width, y: height * 0.6))
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height),
            control1: CGPoint(x: width, y: height * 0.85),
            control2: CGPoint(x: width * 0.7, y: height)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: height * 0.6),
            control1: CGPoint(x: width * 0.3, y: height),
            control2: CGPoint(x: 0, y: height * 0.85)
        )
        path.addLine(to: CGPoint(x: 0, y: height * 0.3))
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: 0),
            control1: CGPoint(x: 0, y: height * 0.15),
            control2: CGPoint(x: width * 0.2, y: 0)
        )

        return path
    }
}
