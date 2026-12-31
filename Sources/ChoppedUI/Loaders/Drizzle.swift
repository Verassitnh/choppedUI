import SwiftUI

public struct Drizzle: View {
    let size: CGFloat
    let color: Color
    let duration: TimeInterval
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let beats = 10
    static let trail = 5
    static let dimmest = 0.1
    static let firstBeats = [[0, 6, 3, 8, 5], [2, 8, 5, 0, 7], [4, 0, 7, 2, 9], [6, 2, 9, 4, 1], [8, 4, 1, 6, 3]]
    private static let tileShare = 8.0 / 68
    private static let pitchShare = 15.0 / 68

    public init(size: CGFloat = 20, color: Color = .white, duration: TimeInterval = 1.5) {
        self.size = size
        self.color = color
        self.duration = duration
    }

    public var body: some View {
        TimelineView(.periodic(from: .now, by: duration / Double(Self.beats))) { context in
            Canvas { canvas, canvasSize in
                let beat = Int((context.date.timeIntervalSinceReferenceDate / duration * Double(Self.beats)).rounded())
                let tile = canvasSize.width * Self.tileShare, pitch = canvasSize.width * Self.pitchShare
                for (row, columns) in Self.firstBeats.enumerated() {
                    for (column, firstBeat) in columns.enumerated() {
                        let square = CGRect(x: CGFloat(column) * pitch, y: CGFloat(row) * pitch, width: tile, height: tile)
                        canvas.fill(Path(square), with: .color(color.opacity(reduceMotion ? Self.stillOpacity(firstBeat) : Self.opacity(firstBeat: firstBeat, at: beat))))
                    }
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    static func opacity(firstBeat: Int, at beat: Int) -> Double {
        let age = ((beat - firstBeat) % beats + beats) % beats
        return age < trail ? 1 - (1 - dimmest) * Double(age) / Double(trail) : dimmest
    }

    static func stillOpacity(_ firstBeat: Int) -> Double { 1 - 0.7 * Double(firstBeat) / Double(beats - 1) }
}
