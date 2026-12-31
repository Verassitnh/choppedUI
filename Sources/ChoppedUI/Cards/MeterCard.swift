import SwiftUI

public struct MeterCard: View {
    let label: String
    let value: String
    let unit: String
    let caption: String
    let color: TrackerColor
    let fraction: Double

    public init(label: String, value: String, unit: String, caption: String, color: TrackerColor, fraction: Double) {
        self.label = label
        self.value = value
        self.unit = unit
        self.caption = caption
        self.color = color
        self.fraction = fraction
    }

    public var body: some View {
        VStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(label).geist(13, .semibold, lineHeight: 17).foregroundStyle(CH.onAccent)
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text(value).geistMono(28, .medium, tracking: -0.05, lineHeight: 32).contentTransition(.numericText())
                    Text(unit).geistMono(16, .medium, lineHeight: 20)
                }
                .foregroundStyle(CH.onAccent)
                Text(caption).geist(12, .medium, lineHeight: 15).foregroundStyle(CH.onAccentSecondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(EdgeInsets(top: 9, leading: 12, bottom: 10, trailing: 8))
            .grainedBackground(color.accent, in: TrackerCardShape.inner)
            SegmentStrip(count: 10, fraction: fraction, accent: color.accent).padding(.horizontal, 10)
        }
        .padding(EdgeInsets(top: 5, leading: 5, bottom: 12, trailing: 5))
        .background(color.tint, in: TrackerCardShape.outer)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(value) \(unit) \(caption)")
    }
}
