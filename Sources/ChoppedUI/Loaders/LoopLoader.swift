import SwiftUI

public struct LoopLoader: View {
    let size: CGFloat
    let color: Color
    let duration: TimeInterval
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let dash = 0.3
    private static let grid: CGFloat = 24
    private static let lineWidth: CGFloat = 2.5
    private static let trackOpacity = 0.2

    public init(size: CGFloat = 24, color: Color = .white, duration: TimeInterval = 1.6) {
        self.size = size
        self.color = color
        self.duration = duration
    }

    public var body: some View {
        TimelineView(.animation) { context in
            let turn = (context.date.timeIntervalSinceReferenceDate / duration).truncatingRemainder(dividingBy: 1)
            Canvas { canvas, canvasSize in
                canvas.scaleBy(x: canvasSize.width / Self.grid, y: canvasSize.height / Self.grid)
                let line = StrokeStyle(lineWidth: Self.lineWidth, lineCap: .round, lineJoin: .round)
                canvas.stroke(Self.track, with: .color(color.opacity(Self.trackOpacity)), style: line)
                if reduceMotion {
                    canvas.stroke(Self.track, with: .color(color.opacity(0.5 + 0.3 * sin(turn * 2 * .pi))), style: line)
                } else {
                    for piece in Self.pieces(at: turn) { canvas.stroke(Self.track.trimmedPath(from: piece.lowerBound, to: piece.upperBound), with: .color(color), style: line) }
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    static func pieces(at turn: Double) -> [ClosedRange<Double>] {
        let end = turn + dash
        return end <= 1 ? [turn...end] : [turn...1, 0...(end - 1)]
    }

    private static let track = Path { path in
        path.move(to: CGPoint(x: 12, y: 12))
        path.addCurve(to: CGPoint(x: 6.5, y: 8), control1: CGPoint(x: 10, y: 9.3), control2: CGPoint(x: 8.4, y: 8))
        path.addArc(center: CGPoint(x: 6.5, y: 12), radius: 4, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: true)
        path.addCurve(to: CGPoint(x: 12, y: 12), control1: CGPoint(x: 8.4, y: 16), control2: CGPoint(x: 10, y: 14.7))
        path.addCurve(to: CGPoint(x: 17.5, y: 8), control1: CGPoint(x: 14, y: 9.3), control2: CGPoint(x: 15.6, y: 8))
        path.addArc(center: CGPoint(x: 17.5, y: 12), radius: 4, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        path.addCurve(to: CGPoint(x: 12, y: 12), control1: CGPoint(x: 15.6, y: 16), control2: CGPoint(x: 14, y: 14.7))
    }
}
