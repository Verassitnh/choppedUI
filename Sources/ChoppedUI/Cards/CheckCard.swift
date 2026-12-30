import SwiftUI

public struct CheckCard: View {
    let title: String
    let glyph: Glyph
    let color: TrackerColor
    let value: String
    let detail: String
    let checkLabel: String
    let check: () -> Void

    public init(title: String, glyph: Glyph, color: TrackerColor, value: String, detail: String, checkLabel: String, check: @escaping () -> Void) {
        self.title = title
        self.glyph = glyph
        self.color = color
        self.value = value
        self.detail = detail
        self.checkLabel = checkLabel
        self.check = check
    }

    public var body: some View {
        TrackerBezel(color: color) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    CardTitle(name: title, glyph: glyph)
                    Text(value).geistPixel(46, lineHeight: 42).foregroundStyle(CH.onAccent)
                    Text(detail).geist(13, .medium, lineHeight: 17).foregroundStyle(CH.onAccentSecondary).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                CheckButton(size: 64, accent: color.accent, label: checkLabel, action: check)
            }
            .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 12))
        }
    }
}

public struct CheckButton: View {
    let size: CGFloat
    let accent: Color
    let label: String
    let action: () -> Void

    public init(size: CGFloat = 44, accent: Color, label: String, action: @escaping () -> Void) {
        self.size = size
        self.accent = accent
        self.label = label
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Circle().fill(.black)
                .frame(width: size, height: size)
                .overlay { GlyphView(.check, size: (size * 0.4).rounded(), color: accent) }
                .contentShape(Circle())
        }
        .buttonStyle(.pressScale)
        .accessibilityLabel(label)
    }
}

public struct ActionCard: View {
    let title: String
    let detail: String
    let glyph: Glyph
    let color: TrackerColor
    let action: () -> Void

    public init(title: String, detail: String, glyph: Glyph, color: TrackerColor, action: @escaping () -> Void) {
        self.title = title
        self.detail = detail
        self.glyph = glyph
        self.color = color
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            TrackerBezel(color: color) {
                HStack(spacing: 12) {
                    IconTile(glyph: glyph)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(title).geist(18, .semibold, tracking: -0.015, lineHeight: 22).foregroundStyle(CH.onAccent)
                        Text(detail).geist(13, .medium, lineHeight: 17).foregroundStyle(CH.onAccentSecondary)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    GlyphView(.chevronRight, size: 16, color: CH.onAccent, strokeWidth: 2.6)
                }
                .padding(14)
            }
        }
        .buttonStyle(.cardPress)
    }
}
