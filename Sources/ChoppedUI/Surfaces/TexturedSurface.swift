import SwiftUI

public struct SurfaceTone: Sendable {
    let light, middle, shade: Color

    public init(light: Color, middle: Color, shade: Color) {
        self.light = light
        self.middle = middle
        self.shade = shade
    }

    public static let indigo = SurfaceTone(light: Color(hex: "#98A0FF"), middle: Color(hex: "#6F78FF"), shade: Color(hex: "#5E68FA"))
    public static let red = SurfaceTone(light: Color(hex: "#FF9C93"), middle: Color(hex: "#FA6B63"), shade: Color(hex: "#EE5750"))
}

public struct TexturedSurface: View {
    let tone: SurfaceTone
    @Environment(\.surfaceGrain) private var grain

    private static let grainShare = 0.75

    public init(_ tone: SurfaceTone) { self.tone = tone }

    public var body: some View {
        GeometryReader { geometry in
            ZStack {
                RadialGradient(stops: [.init(color: tone.light, location: 0), .init(color: tone.middle, location: 0.42), .init(color: tone.shade, location: 1)],
                               center: UnitPoint(x: 0.88, y: -0.12), startRadius: 0, endRadius: geometry.size.width * 1.2)
                if grain > 0 {
                    GripTexture().mask { LinearGradient(colors: [.white, .clear], startPoint: .topTrailing, endPoint: UnitPoint(x: 0.25, y: 0.9)) }
                    GrainOverlay().environment(\.surfaceGrain, grain * Self.grainShare)
                }
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

public struct TopPanel: View {
    let tone: SurfaceTone

    public init(_ tone: SurfaceTone) { self.tone = tone }

    public var body: some View {
        GeometryReader { geometry in
            let distanceFromTop = geometry.frame(in: .global).minY
            TexturedSurface(tone)
                .clipShape(ScreenBottomCorners())
                .frame(width: geometry.size.width, height: max(0, geometry.size.height + distanceFromTop))
                .offset(y: -distanceFromTop)
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

struct ScreenBottomCorners: Shape {
    private static let smallest: CGFloat = 24
    private static let beforeConcentricShapes: CGFloat = 55

    func path(in rect: CGRect) -> Path {
        rounded(rect).union(Path(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height / 2)))
    }

    private func rounded(_ rect: CGRect) -> Path {
        if #available(iOS 26.0, *) {
            ConcentricRectangle(corners: .concentric(minimum: .fixed(Self.smallest)), isUniform: true).path(in: rect)
        } else {
            RoundedRectangle(cornerRadius: Self.beforeConcentricShapes, style: .continuous).path(in: rect)
        }
    }
}

public struct GripOverlay: View {
    let strength: Double
    @Environment(\.surfaceGrain) private var grain

    public init(strength: Double = 1) { self.strength = strength }

    public var body: some View {
        if grain > 0 {
            ZStack {
                GripTexture().opacity(strength)
                GrainOverlay()
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)
        }
    }
}

private struct GripTexture: View {
    var body: some View {
        ZStack {
            DiamondGrip().stroke(.black.opacity(0.24), lineWidth: 0.8)
            DiamondGrip().stroke(.white.opacity(0.24), lineWidth: 0.8).offset(y: 1)
        }
    }
}

struct DiamondGrip: Shape {
    private static let spacing: CGFloat = 12.7

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard rect.width > 0, rect.height > 0 else { return path }
        for x in stride(from: -rect.height, through: rect.width + rect.height, by: Self.spacing) {
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x + rect.height, y: rect.height))
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x - rect.height, y: rect.height))
        }
        return path
    }
}
