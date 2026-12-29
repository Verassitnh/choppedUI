import SwiftUI

public struct CardSchedule: Equatable, Sendable {
    let date: Date
    let done: Bool

    public init(date: Date, done: Bool = false) {
        self.date = date
        self.done = done
    }
}

struct ScheduleStripes: View {
    var body: some View {
        Canvas { ctx, size in
            var path = Path()
            let step: CGFloat = 8
            var x: CGFloat = -size.height
            while x < size.width + size.height {
                path.move(to: CGPoint(x: x, y: size.height))
                path.addLine(to: CGPoint(x: x + size.height, y: 0))
                x += step
            }
            ctx.stroke(path, with: .color(.black.opacity(0.15)), lineWidth: 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct ScheduleTime: View {
    let date: Date
    let color: Color

    var body: some View {
        let parts = Fmt.clockParts(date)
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(parts.time)
                .geistMono(26, .medium, tracking: -0.05, lineHeight: 30)
            Text(parts.meridiem)
                .geistMono(15, .medium, lineHeight: 18)
        }
        .foregroundStyle(color)
        .lineLimit(1)
        .fixedSize()
    }
}
