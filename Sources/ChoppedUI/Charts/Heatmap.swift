import SwiftUI

public struct Heatmap: View {
    public enum Level: Int, Sendable {
        case none, low, medium, full

        var color: Color {
            switch self {
            case .none: ChartColor.track
            case .low: ChartColor.heatLow
            case .medium: ChartColor.heatMid
            case .full: CH.up
            }
        }
    }

    public struct MonthLabel: Identifiable {
        let column: Int
        let text: String
        public var id: Int { column }

        public init(column: Int, text: String) {
            self.column = column
            self.text = text
        }
    }

    public static let weekCount = 12
    private static let left: CGFloat = 22, top: CGFloat = 14, gap: CGFloat = 4

    let levels: [Level]
    let monthLabels: [MonthLabel]
    let width: CGFloat

    public init(levels: [Level], monthLabels: [MonthLabel], width: CGFloat) {
        self.levels = levels
        self.monthLabels = monthLabels
        self.width = width
    }

    public var body: some View {
        let cell = (width - Self.left - CGFloat(Self.weekCount - 1) * Self.gap) / CGFloat(Self.weekCount)
        let pitch = cell + Self.gap
        GrowGroup { grown in
            ZStack(alignment: .topLeading) {
                ForEach(monthLabels) { month in
                    Text(month.text).font(.geistMono(9, .regular)).tracking(0.6)
                        .foregroundStyle(ChartColor.dim)
                        .svgPlaced(x: Self.left + CGFloat(month.column) * pitch, baseline: 9)
                }
                ForEach([(1, "M"), (3, "W"), (5, "F")], id: \.0) { row, letter in
                    Text(letter).font(.geistMono(9, .regular)).foregroundStyle(ChartColor.dim)
                        .svgPlaced(x: 0, baseline: Self.top + CGFloat(row) * pitch + cell / 2 + 3)
                }
                ForEach(0..<Self.weekCount * 7, id: \.self) { i in
                    let column = i / 7, row = i % 7
                    day(i)
                        .frame(width: cell, height: cell)
                        .opacity(grown ? 1 : 0)
                        .scaleEffect(grown ? 1 : 0.6)
                        .animation(Motion.grow.delay(Double(column) * 0.025), value: grown)
                        .offset(x: Self.left + CGFloat(column) * pitch, y: Self.top + CGFloat(row) * pitch)
                }
            }
            .frame(width: width, height: (Self.top + 7 * cell + 6 * Self.gap + 3.2).rounded(), alignment: .topLeading)
        }
    }

    @ViewBuilder private func day(_ index: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        if index < levels.count {
            shape.fill(levels[index].color)
        } else {
            shape.strokeBorder(ChartColor.heatFuture, style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
        }
    }
}
