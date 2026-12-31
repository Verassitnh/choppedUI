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

public struct RowLabel: View {
    let title: String
    let note: String?
    let value: String
    let isDimmed: Bool

    public init(title: String, note: String? = nil, value: String, isDimmed: Bool = false) {
        self.title = title
        self.note = note
        self.value = value
        self.isDimmed = isDimmed
    }

    public var body: some View {
        HStack(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    titleText.lineLimit(1)
                    Spacer(minLength: 0)
                    noteText
                }
                VStack(alignment: .leading, spacing: 1) {
                    titleText.lineLimit(2).fixedSize(horizontal: false, vertical: true)
                    noteText
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text(value).geistMono(17, .medium, tracking: -0.04, lineHeight: 22).foregroundStyle(color).lineLimit(1).fixedSize()
        }
    }

    private var color: Color { isDimmed ? CH.textSecondary : CH.text }
    private var titleText: some View { Text(title).geist(16, .medium, lineHeight: 20).foregroundStyle(color).multilineTextAlignment(.leading) }
    @ViewBuilder private var noteText: some View {
        if let note { Text(note).geist(13, .medium, lineHeight: 17).foregroundStyle(CH.textSecondary).lineLimit(1) }
    }
}

public struct CheckRow: View {
    let title: String
    let note: String?
    let value: String
    let isOn: Bool
    let shape: CheckMark.Shape
    let accent: Color
    let open: (() -> Void)?
    let toggle: () -> Void

    public init(title: String, note: String? = nil, value: String, isOn: Bool, shape: CheckMark.Shape = .round, accent: Color, open: (() -> Void)? = nil, toggle: @escaping () -> Void) {
        self.title = title
        self.note = note
        self.value = value
        self.isOn = isOn
        self.shape = shape
        self.accent = accent
        self.open = open
        self.toggle = toggle
    }

    public var body: some View {
        if let open {
            HStack(spacing: 0) {
                checking {
                    CheckMark(isOn: isOn, shape: shape, accent: accent).padding(.trailing, 12).padding(.vertical, 4).frame(minHeight: 48).contentShape(Rectangle())
                }
                .accessibilityLabel(title)
                Button(action: open) { label.padding(.vertical, 4).frame(minHeight: 48).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityHint("Shows what's in it")
            }
        } else {
            checking {
                HStack(spacing: 12) {
                    CheckMark(isOn: isOn, shape: shape, accent: accent)
                    label
                }
                .padding(.vertical, 4)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
        }
    }

    private var label: some View { RowLabel(title: title, note: note, value: value, isDimmed: isOn) }

    private func checking(@ViewBuilder _ content: () -> some View) -> some View {
        Button(action: toggle, label: content)
            .buttonStyle(.plain)
            .accessibilityAddTraits(isOn ? .isSelected : [])
            .accessibilityValue(isOn ? "Checked" : "Not checked")
    }
}
