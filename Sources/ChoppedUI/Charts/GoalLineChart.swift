import SwiftUI

public struct GoalLine: Identifiable {
    public let id: Int64
    public let name: String
    let color: Color
    let values: [Double]

    public init(id: Int64, name: String, color: Color, values: [Double]) {
        self.id = id
        self.name = name
        self.color = color
        self.values = values
    }

    public var current: Double { values.last ?? 0 }
}

public struct GoalLineChart: View {
    let lines: [GoalLine]
    let highlightedID: Int64?
    let weekLabels: [String]
    let width: CGFloat

    private static let height: CGFloat = 184
    private static let labelBaseline: CGFloat = 170

    public init(lines: [GoalLine], highlightedID: Int64?, weekLabels: [String], width: CGFloat) {
        self.lines = lines
        self.highlightedID = highlightedID
        self.weekLabels = weekLabels
        self.width = width
    }

    private var highlighted: GoalLine? { lines.first { $0.id == highlightedID } }
    private var others: [GoalLine] { lines.filter { $0.id != highlightedID } }
    private var xs: [CGFloat] {
        let step = (width - 50) / CGFloat(max(1, weekLabels.count - 1))
        return weekLabels.indices.map { 6 + CGFloat($0) * step }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            GrowGroup { grown in
                ZStack(alignment: .topLeading) {
                    gridLine(0.5, isGoal: false)
                    gridLine(0.75, isGoal: false)
                    gridLine(1, isGoal: true)
                    ForEach(others.reversed()) { line in
                        curve(line.values).trim(from: 0, to: grown ? 1 : 0)
                            .stroke(line.color.opacity(0.7), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                            .animation(.easeOut(duration: 0.5).delay(0.05), value: grown)
                    }
                    if let highlighted {
                        curve(highlighted.values).trim(from: 0, to: grown ? 1 : 0)
                            .stroke(highlighted.color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                            .animation(.easeOut(duration: 0.5), value: grown)
                    }
                    if let nowX = xs.last {
                        Path { p in
                            p.move(to: CGPoint(x: nowX, y: 10))
                            p.addLine(to: CGPoint(x: nowX, y: 150))
                        }
                        .stroke(ChartColor.nowLine, lineWidth: 1)
                        ForEach([highlighted].compactMap { $0 } + others) { line in
                            endPoint(line, x: nowX)
                                .opacity(grown ? 1 : 0)
                                .animation(Motion.grow.delay(0.4), value: grown)
                        }
                        weekAxis
                        Text("NOW").font(.geistMono(9, .semibold)).foregroundStyle(CH.textMuted)
                            .svgPlaced(x: nowX, baseline: Self.labelBaseline, anchor: .middle)
                    }
                }
                .frame(width: width, height: Self.height, alignment: .topLeading)
            }
            legend
        }
    }

    static func y(_ fraction: Double) -> CGFloat {
        let yAtHalf: CGFloat = 130, pointsPerWhole: CGFloat = 200
        return min(154, max(6, yAtHalf - CGFloat(fraction - 0.5) * pointsPerWhole))
    }

    @ViewBuilder private func gridLine(_ fraction: Double, isGoal: Bool) -> some View {
        let y = Self.y(fraction)
        Path { p in
            p.move(to: CGPoint(x: 0, y: y))
            p.addLine(to: CGPoint(x: width - 38, y: y))
        }
        .stroke(isGoal ? ChartColor.gridStrong : ChartColor.gridFaint,
                style: StrokeStyle(lineWidth: 1, dash: isGoal ? [4, 4] : [2, 4]))
        axisText("\(Int(fraction * 100))%").svgPlaced(x: width - 32, baseline: y + 4)
    }

    private var weekAxis: some View {
        let shown = Array(stride(from: 0, to: weekLabels.count - 1, by: 2))
        return ForEach(shown, id: \.self) { i in
            let x = i == 0 ? 0 : (i == shown.last ? xs[i] - 6 : xs[i])
            axisText(weekLabels[i])
                .svgPlaced(x: x, baseline: Self.labelBaseline, anchor: i == 0 ? .start : .middle)
        }
    }

    private func endPoint(_ line: GoalLine, x: CGFloat) -> some View {
        let radius: CGFloat = line.id == highlightedID ? 5 : 3.5
        return ZStack {
            DotView(color: .black, size: 2 * radius + 2)
            DotView(color: line.color, size: 2 * radius - 2)
        }
        .position(x: x, y: Self.y(line.current))
    }

    private var legend: some View {
        HStack(spacing: 16) {
            ForEach(lines) { line in
                HStack(spacing: 6) {
                    DotView(color: line.color)
                    Text(line.name).geist(11, .medium, lineHeight: 15).frame(height: 15).foregroundStyle(CH.textSecondary)
                }
            }
        }
    }

    private func axisText(_ s: String) -> some View {
        Text(s).font(.geistMono(9, .regular)).foregroundStyle(ChartColor.dim)
    }

    private func curve(_ values: [Double]) -> Path {
        let points = zip(xs, values).map { CGPoint(x: $0, y: Self.y($1)) }
        return Path { p in
            guard let first = points.first else { return }
            p.move(to: first)
            for (from, to) in zip(points, points.dropFirst()) {
                let middle = (from.x + to.x) / 2
                p.addCurve(to: to, control1: CGPoint(x: middle, y: from.y), control2: CGPoint(x: middle, y: to.y))
            }
        }
    }
}
