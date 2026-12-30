import SwiftUI

public struct HeroNumber: View {
    let value: String
    let unit: String
    let size: CGFloat
    let color: Color
    let unitColor: Color

    public init(_ value: String, unit: String, size: CGFloat = 88, color: Color = .white, unitColor: Color = CH.textSecondary) {
        self.value = value
        self.unit = unit
        self.size = size
        self.color = color
        self.unitColor = unitColor
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(value)
                .geistPixel(size, lineHeight: size * 0.95)
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
                .animation(.snappy, value: value)
            Text(unit).geistMono(max(13, size * 0.18), .medium, lineHeight: max(17, size * 0.23)).foregroundStyle(unitColor)
        }
        .accessibilityElement(children: .combine)
    }
}

public struct StackBar: View {
    public struct Part: Identifiable {
        let name: String
        let share: Double
        let color: Color
        public var id: String { name }

        public init(name: String, share: Double, color: Color) {
            self.name = name
            self.share = share
            self.color = color
        }
    }

    let parts: [Part]
    let height: CGFloat

    public init(parts: [Part], height: CGFloat = 4) {
        self.parts = parts
        self.height = height
    }

    public var body: some View {
        GeometryReader { geometry in
            let widths = SplitBar.widths(parts.map(\.share), scale: max(parts.reduce(0) { $0 + $1.share }, 0.0001), width: geometry.size.width)
            HStack(spacing: 2) {
                ForEach(Array(parts.enumerated()), id: \.element.id) { index, part in
                    RoundedRectangle(cornerRadius: 2, style: .continuous).fill(part.color).frame(width: widths[index])
                }
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel(parts.map { "\($0.name) \(Int(($0.share * 100).rounded())) percent" }.joined(separator: ", "))
    }
}
