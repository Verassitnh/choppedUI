import SwiftUI

public struct CheckMark: View {
    public enum Shape: Sendable { case round, square }

    let isOn: Bool
    let shape: Shape
    let accent: Color
    let size: CGFloat

    public init(isOn: Bool, shape: Shape = .round, accent: Color, size: CGFloat = 28) {
        self.isOn = isOn
        self.shape = shape
        self.accent = accent
        self.size = size
    }

    public var body: some View {
        let outline = RoundedRectangle(cornerRadius: shape == .round ? size / 2 : size * 0.32, style: .continuous)
        outline
            .fill(isOn ? accent : .clear)
            .overlay { outline.strokeBorder(isOn ? .clear : CH.textTertiary, lineWidth: 2) }
            .overlay { GlyphView(.check, size: size * 0.5, color: isOn ? .black : .clear) }
            .frame(width: size, height: size)
    }
}

public struct CheckRow: View {
    let title: String
    let note: String?
    let value: String
    let isOn: Bool
    let shape: CheckMark.Shape
    let accent: Color
    let toggle: () -> Void

    public init(title: String, note: String? = nil, value: String, isOn: Bool, shape: CheckMark.Shape = .round, accent: Color, toggle: @escaping () -> Void) {
        self.title = title
        self.note = note
        self.value = value
        self.isOn = isOn
        self.shape = shape
        self.accent = accent
        self.toggle = toggle
    }

    public var body: some View {
        Button(action: toggle) {
            HStack(spacing: 12) {
                CheckMark(isOn: isOn, shape: shape, accent: accent)
                Text(title).geist(16, .medium, lineHeight: 20).foregroundStyle(isOn ? CH.textSecondary : CH.text).lineLimit(1)
                Spacer(minLength: 8)
                if let note { Text(note).geist(13, .medium, lineHeight: 17).foregroundStyle(CH.textSecondary).lineLimit(1).layoutPriority(-1) }
                Text(value).geistMono(17, .medium, tracking: -0.04, lineHeight: 22).foregroundStyle(isOn ? CH.textSecondary : CH.text)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityValue(isOn ? "Checked" : "Not checked")
    }
}
