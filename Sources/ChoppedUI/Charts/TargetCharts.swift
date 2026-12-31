import SwiftUI

public struct TargetBar: Identifiable {
    public let id: String
    let label: String
    let value: Double
    let valueText: String
    let isSelected: Bool
    let spokenName: String

    public init(id: String, label: String, value: Double, valueText: String, isSelected: Bool, spokenName: String? = nil) {
        self.id = id
        self.label = label
        self.value = value
        self.valueText = valueText
        self.isSelected = isSelected
        self.spokenName = spokenName ?? label
    }

    var spokenLabel: String { "\(spokenName), \(value > 0 ? valueText : "nothing yet")" }
}

public struct TargetBars: View {
    let bars: [TargetBar]
    let target: Double
    let accent: Color
    let height: CGFloat
    let select: ((String) -> Void)?

    public init(bars: [TargetBar], target: Double, accent: Color, height: CGFloat = 96, select: ((String) -> Void)? = nil) {
        self.bars = bars
        self.target = target
        self.accent = accent
        self.height = height
        self.select = select
    }

    static func heights(of values: [Double], target: Double, height: CGFloat) -> [CGFloat] {
        let scale = max(target, values.max() ?? 0)
        return values.map { scale > 0 ? (CGFloat($0 / scale) * height).rounded() : 0 }
    }

    public var body: some View {
        let values = bars.map(\.value)
        let heights = Self.heights(of: values, target: target, height: height)
        let targetHeight = Self.heights(of: values + [target], target: target, height: height).last ?? 0
        GrowGroup { grown in
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(bars.enumerated()), id: \.element.id) { index, bar in
                    OptionalButton(action: select.map { select in { select(bar.id) } }) {
                        VStack(spacing: 6) {
                            Text(bar.value > 0 ? bar.valueText : " ")
                                .geistMono(10, .medium, tracking: -0.03, lineHeight: 14)
                                .foregroundStyle(bar.isSelected ? Color.white : CH.textSecondary)
                                .lineLimit(1)
                                .fixedSize()
                            ZStack(alignment: .bottom) {
                                Color.clear.frame(height: height)
                                if bar.value > 0 {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(bar.isSelected ? accent : CH.past)
                                        .frame(height: heights[index])
                                        .growIn(grown, delay: Double(index) * 0.03)
                                } else {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .strokeBorder(bar.isSelected ? CH.textSecondary : CH.pastMid, lineWidth: 1.5)
                                        .frame(height: targetHeight)
                                }
                            }
                            Text(bar.label)
                                .geist(13, bar.isSelected ? .semibold : .medium, lineHeight: 16)
                                .foregroundStyle(bar.isSelected ? Color.white : CH.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(bar.spokenLabel)
                    }
                    .accessibilityAddTraits(bar.isSelected ? .isSelected : [])
                }
            }
            .overlay(alignment: .bottom) {
                HorizontalLine()
                    .stroke(Color.white.opacity(0.34), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    .frame(height: 1)
                    .offset(y: -(22 + targetHeight + 2))
                    .allowsHitTesting(false)
            }
        }
    }
}

public struct TargetLineChart: View {
    public struct Point: Equatable, Sendable {
        let at: Double
        let value: Double

        public init(at: Double, value: Double) {
            self.at = at
            self.value = value
        }
    }

    let readings: [Point]
    let trend: [Point]
    let target: [Point]
    let accent: Color
    let startLabel: String
    let endLabel: String
    let format: (Double) -> String

    public init(readings: [Point], trend: [Point], target: [Point], accent: Color, startLabel: String, endLabel: String, format: @escaping (Double) -> String) {
        self.readings = readings
        self.trend = trend
        self.target = target
        self.accent = accent
        self.startLabel = startLabel
        self.endLabel = endLabel
        self.format = format
    }

    private static let labelWidth: CGFloat = 42
    private static let captionHeight: CGFloat = 26

    static func gridValues(in range: ClosedRange<Double>) -> [Double] {
        let span = range.upperBound - range.lowerBound
        let step = [0.5, 1, 2, 5, 10, 20, 50].first { span / $0 <= 3 } ?? 100
        return Array(stride(from: (range.lowerBound / step).rounded(.up) * step, through: range.upperBound, by: step))
    }

    private var range: ClosedRange<Double> {
        let values = (readings + trend + target).map(\.value)
        let low = values.min() ?? 0, high = values.max() ?? 1
        let margin = max((high - low) * 0.12, 0.25)
        return (low - margin)...(high + margin)
    }

    public var body: some View {
        let range = range
        Canvas { context, size in
            let plot = CGSize(width: size.width - Self.labelWidth, height: size.height - Self.captionHeight)
            func place(_ point: Point) -> CGPoint {
                CGPoint(x: 4 + point.at * (plot.width - 8), y: (1 - (point.value - range.lowerBound) / (range.upperBound - range.lowerBound)) * plot.height)
            }
            func line(_ points: [Point]) -> Path { Path { $0.addLines(points.map(place)) } }
            for value in Self.gridValues(in: range) {
                let y = place(Point(at: 0, value: value)).y
                context.stroke(Path { $0.move(to: CGPoint(x: 0, y: y)); $0.addLine(to: CGPoint(x: plot.width, y: y)) }, with: .color(CH.past), lineWidth: 1)
                context.draw(Text(format(value)).font(.geistMono(11)).foregroundColor(CH.textSecondary), at: CGPoint(x: size.width, y: y), anchor: .trailing)
            }
            context.stroke(line(target), with: .color(CH.textMuted), style: StrokeStyle(lineWidth: 1.5, dash: [3, 4]))
            for reading in readings {
                let center = place(reading)
                context.fill(Path(ellipseIn: CGRect(x: center.x - 3, y: center.y - 3, width: 6, height: 6)), with: .color(CH.pastLight))
            }
            context.stroke(line(trend), with: .color(accent), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            if let last = trend.last.map(place) {
                context.fill(Path(ellipseIn: CGRect(x: last.x - 8, y: last.y - 8, width: 16, height: 16)), with: .color(CH.bg))
                context.fill(Path(ellipseIn: CGRect(x: last.x - 6, y: last.y - 6, width: 12, height: 12)), with: .color(accent))
            }
            context.draw(Text(startLabel).font(.geistMono(11)).foregroundColor(CH.textSecondary), at: CGPoint(x: 0, y: size.height - 6), anchor: .leading)
            context.draw(Text(endLabel).font(.geistMono(11)).foregroundColor(CH.textSecondary), at: CGPoint(x: plot.width, y: size.height - 6), anchor: .trailing)
        }
        .frame(height: 170)
        .accessibilityElement()
        .accessibilityLabel("From \(trend.first.map { format($0.value) } ?? "nothing") to \(trend.last.map { format($0.value) } ?? "nothing")")
    }
}
