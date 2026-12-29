import SwiftUI

public struct SectionLabel<Trailing: View>: View {
    let title: String
    let trailing: Trailing

    public init(title: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 12) {
            SectionLabelText(title)
            Spacer(minLength: 0)
            trailing
        }
    }
}

extension SectionLabel where Trailing == SectionValueText? {
    public init(_ title: String, value: String? = nil) {
        self.title = title
        trailing = value.map { SectionValueText($0) }
    }
}

public struct SectionLabelText: View {
    let text: String

    public init(_ text: String) { self.text = text }

    public var body: some View {
        Text(text.uppercased())
            .geistMono(11, .medium, tracking: 0.08, lineHeight: 14)
            .foregroundStyle(CH.textTertiary)
            .lineLimit(1)
    }
}

public struct SectionValueText: View {
    let text: String
    let color: Color

    public init(_ text: String, color: Color = CH.textMuted) {
        self.text = text
        self.color = color
    }

    public var body: some View {
        Text(text)
            .geistMono(12, .medium, tracking: -0.01, lineHeight: 16)
            .foregroundStyle(color)
            .lineLimit(1)
    }
}
