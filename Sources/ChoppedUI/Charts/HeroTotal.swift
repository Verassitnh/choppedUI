import SwiftUI

public struct HeroTotal: View {
    let label: String
    let total: TimeInterval
    let previous: TimeInterval
    let comparedTo: String

    public init(label: String, total: TimeInterval, previous: TimeInterval, comparedTo: String) {
        self.label = label
        self.total = total
        self.previous = previous
        self.comparedTo = comparedTo
    }

    public var body: some View {
        let change = total - previous
        VStack(spacing: 8) {
            SectionLabelText(label).frame(height: 14)
            Text(Fmt.hm(total))
                .geistPixel(112).frame(height: 112)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText(value: total))
                .animation(.snappy, value: total)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("\(change < 0 ? "↓" : "↑") \(Fmt.hm(abs(change)))")
                    .geistMono(14, .medium, tracking: -0.01, lineHeight: 18).frame(height: 18)
                    .foregroundStyle(change < 0 ? CH.textSecondary : CH.up)
                    .contentTransition(.numericText(value: change))
                Text([Fmt.signedPercent(total, vs: previous), comparedTo].compactMap { $0 }.joined(separator: " "))
                    .geistMono(12, .medium, tracking: -0.01, lineHeight: 16).frame(height: 16)
                    .foregroundStyle(CH.textTertiary)
            }
        }
    }
}

public struct ProgressCapsule: View {
    let fraction: Double
    let fill: Color
    let track: Color
    let height: CGFloat

    public init(fraction: Double, fill: Color, track: Color, height: CGFloat) {
        self.fraction = fraction
        self.fill = fill
        self.track = track
        self.height = height
    }

    public var body: some View {
        GrowGroup { grown in
            Capsule().fill(track)
                .frame(height: height)
                .overlay(alignment: .leading) {
                    GeometryReader { g in
                        Capsule().fill(fill)
                            .frame(width: (g.size.width * min(1, (fraction * 100).rounded() / 100)).rounded())
                            .growIn(grown, axis: .horizontal)
                    }
                }
        }
    }
}

public struct StatColumns: View {
    public struct Stat: Identifiable {
        let value: String
        let label: String
        public var id: String { label }

        public init(_ value: String, _ label: String) {
            self.value = value
            self.label = label
        }
    }

    let stats: [Stat]

    public init(_ stats: [Stat]) { self.stats = stats }

    public var body: some View {
        HStack(alignment: .top) {
            ForEach(Array(stats.enumerated()), id: \.offset) { index, stat in
                if index > 0 { Spacer(minLength: 8) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(stat.value).geistMono(18, .medium, tracking: -0.02, lineHeight: 22).frame(height: 22)
                        .foregroundStyle(CH.text)
                        .contentTransition(.numericText())
                    Text(stat.label).geist(11, .medium, lineHeight: 15).frame(height: 15)
                        .foregroundStyle(CH.textTertiary)
                }
            }
        }
    }
}
