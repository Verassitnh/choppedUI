import SwiftUI

public struct SegmentStrip: View {
    let count: Int
    let fraction: Double
    let accent: Color
    let height: CGFloat
    let unfilled: Color
    let planned: Double
    let animated: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(count: Int = 20, fraction: Double, accent: Color, height: CGFloat = 6,
                unfilled: Color? = nil, planned: Double = 0, animated: Bool = true) {
        self.count = count
        self.fraction = fraction
        self.accent = accent
        self.height = height
        self.unfilled = unfilled ?? accent.opacity(0.2)
        self.planned = planned
        self.animated = animated
    }

    var filled: Int { ticks(fraction) }
    var filledOrPlanned: Int { planned > 0 ? max(filled, ticks(fraction + planned)) : filled }

    private func ticks(_ share: Double) -> Int { max(0, min(count, Int((share * Double(count)).rounded()))) }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(i < filled ? accent : unfilled)
                    .overlay {
                        if i >= filled, i < filledOrPlanned { PlannedStripes(color: accent) }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                    .frame(height: height)
                    .frame(maxWidth: .infinity)
                    .animation(animated && !reduceMotion ? .easeOut(duration: 0.18).delay(Double(i) * 0.012) : nil,
                               value: filled)
            }
        }
        .accessibilityElement()
        .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: String {
        let done = "\(Int((fraction * 100).rounded())) percent"
        return planned > 0 ? "\(done), \(Int((planned * 100).rounded())) percent more planned" : done
    }
}

struct PlannedStripes: View {
    let color: Color

    var body: some View {
        Canvas { context, size in
            var stripes = Path()
            for x in stride(from: -size.height, to: size.width + size.height, by: 5) {
                stripes.move(to: CGPoint(x: x, y: size.height))
                stripes.addLine(to: CGPoint(x: x + size.height, y: 0))
            }
            context.stroke(stripes, with: .color(color.opacity(0.75)), lineWidth: 2)
        }
        .allowsHitTesting(false)
    }
}
