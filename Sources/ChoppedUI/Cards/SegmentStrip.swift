import SwiftUI

public struct SegmentStrip: View {
    let count: Int
    let fraction: Double
    let accent: Color
    let height: CGFloat
    let unfilled: Color
    let animated: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(count: Int = 20, fraction: Double, accent: Color, height: CGFloat = 6,
                unfilled: Color? = nil, animated: Bool = true) {
        self.count = count
        self.fraction = fraction
        self.accent = accent
        self.height = height
        self.unfilled = unfilled ?? accent.opacity(0.2)
        self.animated = animated
    }

    var filled: Int { max(0, min(count, Int((fraction * Double(count)).rounded()))) }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(i < filled ? accent : unfilled)
                    .frame(height: height)
                    .frame(maxWidth: .infinity)
                    .animation(animated && !reduceMotion ? .easeOut(duration: 0.18).delay(Double(i) * 0.012) : nil,
                               value: filled)
            }
        }
        .accessibilityElement()
        .accessibilityValue("\(Int((fraction * 100).rounded())) percent")
    }
}
