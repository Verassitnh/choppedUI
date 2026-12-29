import SwiftUI

public struct ComparisonItem: Identifiable {
    public let id: Int64
    let name: String
    let color: Color
    let current: TimeInterval
    let previous: TimeInterval

    public init(id: Int64, name: String, color: Color, current: TimeInterval, previous: TimeInterval) {
        self.id = id
        self.name = name
        self.color = color
        self.current = current
        self.previous = previous
    }
}

extension [ComparisonItem] {
    public var currentTotal: TimeInterval { reduce(0) { $0 + $1.current } }
    public var previousTotal: TimeInterval { reduce(0) { $0 + $1.previous } }
}

public struct ComparisonBars: View {
    let items: [ComparisonItem]
    let currentLabel: String
    let previousLabel: String
    let width: CGFloat

    public init(items: [ComparisonItem], currentLabel: String, previousLabel: String, width: CGFloat) {
        self.items = items
        self.currentLabel = currentLabel
        self.previousLabel = previousLabel
        self.width = width
    }

    public var body: some View {
        let scale = max(items.currentTotal, items.previousTotal)
        GrowGroup { grown in
            VStack(alignment: .leading, spacing: 6) {
                SplitBar(parts: items.map { ($0.color, $0.current) }, scale: scale, width: width, height: 10, grown: grown)
                caption(currentLabel, items.currentTotal, labelColor: CH.textTertiary, valueColor: CH.textMuted)
                Color.clear.frame(height: 4)
                SplitBar(parts: items.map { ($0.color.opacity(0x52 / 255), $0.previous) }, scale: scale, width: width, height: 6, grown: grown)
                caption(previousLabel, items.previousTotal, labelColor: ChartColor.dim, valueColor: CH.textTertiary)
            }
        }
    }

    private func caption(_ label: String, _ value: TimeInterval, labelColor: Color, valueColor: Color) -> some View {
        HStack(spacing: 12) {
            Text(label).geistMono(9, .medium, tracking: 0.08, lineHeight: 13).frame(height: 13).foregroundStyle(labelColor)
            Spacer(minLength: 0)
            Text(Fmt.hm(value)).geistMono(11, .medium, tracking: -0.01, lineHeight: 15).frame(height: 15).foregroundStyle(valueColor)
                .contentTransition(.numericText())
        }
    }
}

struct SplitBar: View {
    let parts: [(color: Color, value: Double)]
    let scale: Double
    let width: CGFloat
    let height: CGFloat
    let grown: Bool

    private static let gap: CGFloat = 2

    static func widths(_ values: [Double], scale: Double, width: CGFloat) -> [CGFloat] {
        let gaps = CGFloat(max(0, values.count - 1)) * gap
        let shares = values.map { scale > 0 ? CGFloat($0 / scale) * width : 0 }
        let sum = shares.reduce(0, +)
        let shrinkToFit = sum + gaps > width && sum > 0 ? (width - gaps) / sum : 1
        return shares.map { $0 * shrinkToFit }
    }

    var body: some View {
        let visible = parts.filter { $0.value > 0 }
        let widths = Self.widths(visible.map(\.value), scale: scale, width: width)
        HStack(spacing: Self.gap) {
            ForEach(Array(visible.enumerated()), id: \.offset) { i, part in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(part.color)
                    .frame(width: widths[i], height: height)
                    .growIn(grown, axis: .horizontal, delay: Double(i) * 0.05)
            }
        }
        .frame(height: height)
    }
}

public struct ComparisonTable: View {
    let items: [ComparisonItem]

    public init(items: [ComparisonItem]) { self.items = items }

    public var body: some View {
        VStack(spacing: 0) {
            header
            ForEach(items) { row($0) }
            total
        }
    }

    private var header: some View {
        HStack(spacing: 0) {
            heading("TRACKER").frame(maxWidth: .infinity, alignment: .leading)
            heading("NOW").frame(width: 60, alignment: .trailing)
            heading("LAST").frame(width: 56, alignment: .trailing)
            deltaHeadingInSystemFont
                .frame(height: 13).frame(width: 58, alignment: .trailing)
        }
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) { CH.raised.frame(height: 1).offset(y: 1) }
        .padding(.bottom, 1)
    }

    private var deltaHeadingInSystemFont: some View {
        Text("Δ").font(.system(size: 9, weight: .medium)).tracking(0.72).padding(.trailing, 0.67)
            .foregroundStyle(ChartColor.dim)
    }

    private func row(_ item: ComparisonItem) -> some View {
        HStack(spacing: 0) {
            HStack(spacing: 10) {
                DotView(color: item.color)
                Text(item.name)
                    .geist(14, .medium, lineHeight: 18).frame(height: 18)
                    .foregroundStyle(ChartColor.rowName)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            cell(item.current, width: 60, color: CH.text)
            cell(item.previous, width: 56, color: ChartColor.dim)
            delta(item.current - item.previous)
        }
        .frame(height: 43)
        .overlay(alignment: .bottom) { ChartColor.rule.frame(height: 1).offset(y: 1) }
        .padding(.bottom, 1)
    }

    private var total: some View {
        HStack(spacing: 0) {
            Text("TOTAL").geistMono(10, .medium, tracking: 0.08, lineHeight: 14).frame(height: 14).foregroundStyle(CH.textMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
            cell(items.currentTotal, width: 60, color: .white)
            cell(items.previousTotal, width: 56, color: ChartColor.dim)
            delta(items.currentTotal - items.previousTotal)
        }
        .frame(height: 44)
    }

    private func heading(_ s: String) -> some View {
        Text(s).geistMono(9, .medium, tracking: 0.08, lineHeight: 13).frame(height: 13).foregroundStyle(ChartColor.dim)
    }

    private func cell(_ value: TimeInterval, width: CGFloat, color: Color) -> some View {
        Text(Fmt.hm(value)).geistMono(14, .medium, tracking: -0.01, lineHeight: 18).frame(height: 18).foregroundStyle(color)
            .contentTransition(.numericText())
            .frame(width: width, alignment: .trailing)
    }

    private func delta(_ d: TimeInterval) -> some View {
        Text(Fmt.delta(d)).geistMono(12, .medium, tracking: -0.01, lineHeight: 16).frame(height: 16)
            .foregroundStyle(d > 0 ? CH.up : CH.textSecondary)
            .contentTransition(.numericText())
            .frame(width: 58, alignment: .trailing)
    }
}

public struct RankedBars: View {
    public struct Item: Identifiable {
        public let id: Int64
        let name: String
        let color: Color
        let count: Int
        let seconds: TimeInterval
        let accessibilityLabel: String

        public init(id: Int64, name: String, color: Color, count: Int, seconds: TimeInterval, accessibilityLabel: String) {
            self.id = id
            self.name = name
            self.color = color
            self.count = count
            self.seconds = seconds
            self.accessibilityLabel = accessibilityLabel
        }
    }

    let items: [Item]
    let width: CGFloat

    public init(items: [Item], width: CGFloat) {
        self.items = items
        self.width = width
    }

    public var body: some View {
        let longest = max(items.map(\.seconds).max() ?? 0, 1)
        GrowGroup { grown in
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { i, item in
                    VStack(alignment: .leading, spacing: 8) {
                        caption(item)
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(item.color.opacity(0.7))
                            .frame(width: max(4, width * item.seconds / longest), height: 4)
                            .growIn(grown, axis: .horizontal, delay: Double(i) * 0.05)
                    }
                    .padding(.vertical, 10)
                    .overlay(alignment: .bottom) { ChartColor.rule.frame(height: 1) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(item.accessibilityLabel)
                }
            }
        }
    }

    private func caption(_ item: Item) -> some View {
        HStack(spacing: 10) {
            DotView(color: item.color)
            Text(item.name)
                .geist(14, .medium, lineHeight: 18)
                .foregroundStyle(ChartColor.rowName)
                .lineLimit(1)
            Spacer(minLength: 8)
            Text("\(item.count)×")
                .geistMono(12, .medium, tracking: -0.01, lineHeight: 16)
                .foregroundStyle(ChartColor.dim)
            Text(Fmt.hm(item.seconds))
                .geistMono(14, .medium, tracking: -0.01, lineHeight: 18)
                .foregroundStyle(CH.text)
                .frame(minWidth: 48, alignment: .trailing)
                .contentTransition(.numericText())
        }
    }
}
