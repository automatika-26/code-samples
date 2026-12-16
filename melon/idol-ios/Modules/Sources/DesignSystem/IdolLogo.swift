import SwiftUI

/// Логотип IDOL. Контур снят с idol.ru (viewBox 111 × 34) и пересчитан в
/// абсолютные координаты, поэтому масштабируется без потерь и красится как текст.
public struct IdolLogo: View {
    public init() {}

    public var body: some View {
        IdolLogoShape()
            .fill(style: FillStyle(eoFill: true))
            .aspectRatio(IdolLogoShape.aspectRatio, contentMode: .fit)
            .accessibilityLabel("IDOL")
    }
}

public struct IdolLogoShape: Shape {
    public static let aspectRatio: CGFloat = 111 / 34

    public init() {}

    public func path(in rect: CGRect) -> Path {
        let sx = rect.width / 111
        let sy = rect.height / 34
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + (x - 5) * sx, y: rect.minY + y * sy)
        }
        var path = Path()
        path.move(to: p(19.620, 4.595))
        path.addLine(to: p(7.214, 10.182))
        path.addLine(to: p(5.000, 5.586))
        path.addLine(to: p(17.404, 0.000))
        path.closeSubpath()
        path.move(to: p(16.539, 33.618))
        path.addLine(to: p(9.484, 33.618))
        path.addLine(to: p(9.484, 11.778))
        path.addLine(to: p(16.539, 11.778))
        path.closeSubpath()
        path.move(to: p(36.727, 11.779))
        path.addLine(to: p(21.803, 11.779))
        path.addLine(to: p(21.803, 33.619))
        path.addLine(to: p(36.758, 33.619))
        path.addCurve(to: p(52.622, 22.993), control1: p(49.926, 33.619), control2: p(52.622, 27.689))
        path.addLine(to: p(52.622, 22.113))
        path.addCurve(to: p(36.727, 11.779), control1: p(52.622, 17.210), control2: p(49.766, 11.779))
        path.move(to: p(36.184, 28.362))
        path.addLine(to: p(28.857, 28.362))
        path.addLine(to: p(28.857, 16.945))
        path.addLine(to: p(36.184, 16.945))
        path.addCurve(to: p(45.232, 22.551), control1: p(44.292, 16.945), control2: p(45.232, 20.322))
        path.addLine(to: p(45.232, 22.727))
        path.addCurve(to: p(36.184, 28.362), control1: p(45.232, 24.959), control2: p(44.167, 28.362))
        path.move(to: p(73.110, 11.397))
        path.addCurve(to: p(88.941, 22.201), control1: p(87.278, 11.397), control2: p(88.941, 18.297))
        path.addLine(to: p(88.941, 23.081))
        path.addCurve(to: p(73.110, 34.000), control1: p(88.941, 26.924), control2: p(87.307, 34.000))
        path.addLine(to: p(71.809, 34.000))
        path.addCurve(to: p(55.945, 23.080), control1: p(57.547, 34.000), control2: p(55.945, 26.925))
        path.addLine(to: p(55.945, 22.190))
        path.addCurve(to: p(71.809, 11.387), control1: p(55.945, 18.286), control2: p(57.542, 11.387))
        path.closeSubpath()
        path.move(to: p(81.557, 22.404))
        path.addCurve(to: p(72.445, 16.681), control1: p(81.557, 19.909), control2: p(80.072, 16.681))
        path.addCurve(to: p(63.330, 22.404), control1: p(64.693, 16.681), control2: p(63.330, 19.909))
        path.addLine(to: p(63.330, 22.758))
        path.addCurve(to: p(72.445, 28.692), control1: p(63.330, 25.253), control2: p(64.815, 28.692))
        path.addCurve(to: p(81.557, 22.822), control1: p(80.013, 28.692), control2: p(81.557, 25.338))
        path.closeSubpath()
        path.move(to: p(100.347, 28.187))
        path.addLine(to: p(100.347, 11.779))
        path.addLine(to: p(93.292, 11.779))
        path.addLine(to: p(93.292, 33.605))
        path.addLine(to: p(116.000, 33.605))
        path.addLine(to: p(116.000, 28.187))
        path.closeSubpath()
        return path
    }
}
