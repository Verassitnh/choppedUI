import SwiftUI

public struct ShimmerText: View {
    let text: String
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let duration: TimeInterval = 1.9
    private static let bandWidth = 0.35

    public init(_ text: String, size: CGFloat = 16) {
        self.text = text
        self.size = size
    }

    public var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            Text(text)
                .geist(size, .medium, lineHeight: size * 1.35)
                .foregroundStyle(reduceMotion ? AnyShapeStyle(CH.textMuted) : AnyShapeStyle(Self.light(at: Self.turn(context.date))))
        }
        .contentTransition(.opacity)
        .accessibilityLabel(text)
    }

    static func turn(_ date: Date) -> Double { (date.timeIntervalSinceReferenceDate / duration).truncatingRemainder(dividingBy: 1) }

    private static func light(at turn: Double) -> LinearGradient {
        let middle = -bandWidth + turn * (1 + 2 * bandWidth)
        return LinearGradient(colors: [CH.textSecondary, .white, CH.textSecondary], startPoint: UnitPoint(x: middle - bandWidth, y: 0.3), endPoint: UnitPoint(x: middle + bandWidth, y: 0.7))
    }
}
