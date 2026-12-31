import SwiftUI

public struct CheckMark: View {
    public enum Shape: Sendable { case round, square }

    let isOn: Bool
    let shape: Shape
    let accent: Color
    let size: CGFloat
    let outlineColor: Color

    public init(isOn: Bool, shape: Shape = .round, accent: Color, size: CGFloat = 28, outlineColor: Color = CH.textTertiary) {
        self.isOn = isOn
        self.shape = shape
        self.accent = accent
        self.size = size
        self.outlineColor = outlineColor
    }

    public var body: some View {
        let outline = RoundedRectangle(cornerRadius: shape == .round ? size / 2 : size * 0.32, style: .continuous)
        outline
            .fill(isOn ? accent : .clear)
            .overlay { outline.strokeBorder(isOn ? .clear : outlineColor, lineWidth: 2) }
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
    let isHighlighted: Bool
    let open: (() -> Void)?
    let toggle: () -> Void

    public init(title: String, note: String? = nil, value: String, isOn: Bool, shape: CheckMark.Shape = .round, accent: Color,
                isHighlighted: Bool = false, open: (() -> Void)? = nil, toggle: @escaping () -> Void) {
        self.title = title
        self.note = note
        self.value = value
        self.isOn = isOn
        self.shape = shape
        self.accent = accent
        self.isHighlighted = isHighlighted
        self.open = open
        self.toggle = toggle
    }

    public var body: some View {
        if isHighlighted {
            content
                .padding(.horizontal, 8)
                .background(accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else {
            content
        }
    }

    @ViewBuilder private var content: some View {
        if let open {
            HStack(spacing: 12) {
                Button(action: toggle) { mark.contentShape(Rectangle().inset(by: -10)) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(title)
                    .modifier(CheckedState(isOn: isOn))
                Button(action: open) { words.frame(minHeight: 48).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityHint("Shows details")
            }
        } else {
            Button(action: toggle) {
                HStack(spacing: 12) {
                    mark
                    words
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .modifier(CheckedState(isOn: isOn))
        }
    }

    private var mark: some View {
        CheckMark(isOn: isOn, shape: shape, accent: isHighlighted ? .white : accent, outlineColor: isHighlighted ? .black.opacity(0.55) : CH.textTertiary)
    }

    private var words: some View {
        HStack(spacing: 12) {
            Text(title).geist(16, isHighlighted ? .semibold : .medium, lineHeight: 20).foregroundStyle(titleColor).lineLimit(1)
            Spacer(minLength: 8)
            if let note {
                Text(note).geist(13, .medium, lineHeight: 17).foregroundStyle(isHighlighted ? CH.onAccentSecondary : CH.textSecondary).lineLimit(1).layoutPriority(-1)
            }
            Text(value).geistMono(17, .medium, tracking: -0.04, lineHeight: 22).foregroundStyle(titleColor)
        }
    }

    private var titleColor: Color {
        if isHighlighted { return CH.onAccent }
        return isOn ? CH.textSecondary : CH.text
    }
}

private struct CheckedState: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        content
            .accessibilityAddTraits(isOn ? .isSelected : [])
            .accessibilityValue(isOn ? "Checked" : "Not checked")
    }
}
