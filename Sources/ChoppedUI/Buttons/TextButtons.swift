import SwiftUI

public struct PrimaryButton: View {
    let title: String
    let isBusy: Bool
    let action: () -> Void

    public init(_ title: String, isBusy: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isBusy = isBusy
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .geist(17, .semibold, lineHeight: 22)
                    .opacity(isBusy ? 0 : 1)
                if isBusy { ProgressView().tint(.black) }
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(.white, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.pressScale)
    }
}

public struct LinkButton: View {
    let title: String
    let size: CGFloat
    let color: Color
    let action: () -> Void

    public init(_ title: String, size: CGFloat = 13, color: Color = CH.textMuted, action: @escaping () -> Void) {
        self.title = title
        self.size = size
        self.color = color
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title.uppercased())
                .geistMono(size, .medium, tracking: 0.08, lineHeight: 16)
                .foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

public struct CapsLabel: View {
    let title: String
    let color: Color
    let fillsWidth: Bool
    let verticalPadding: CGFloat

    public init(_ title: String, color: Color, fillsWidth: Bool = false, verticalPadding: CGFloat = 8) {
        self.title = title
        self.color = color
        self.fillsWidth = fillsWidth
        self.verticalPadding = verticalPadding
    }

    public var body: some View {
        Text(title)
            .geistMono(13, .medium, tracking: 0.08, lineHeight: 16)
            .foregroundStyle(color)
            .padding(.vertical, verticalPadding)
            .padding(.horizontal, fillsWidth ? 0 : 16)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            .contentShape(Rectangle())
    }
}

public struct CapsButton: View {
    let label: CapsLabel
    let action: () -> Void

    public init(_ title: String, color: Color, fillsWidth: Bool = false, action: @escaping () -> Void) {
        label = CapsLabel(title, color: color, fillsWidth: fillsWidth)
        self.action = action
    }

    public var body: some View {
        Button(action: action) { label }
            .buttonStyle(.pressScale)
    }
}

public struct BlockButton: View {
    public enum Kind: Sendable {
        case primary(glyphColor: Color)
        case secondary
    }

    public static let cornerRadius: CGFloat = 22

    let title: String
    let glyph: Glyph?
    let glyphSize: CGFloat
    let kind: Kind
    let action: () -> Void

    public init(_ title: String, glyph: Glyph? = nil, glyphSize: CGFloat = 18, kind: Kind, action: @escaping () -> Void) {
        self.title = title
        self.glyph = glyph
        self.glyphSize = glyphSize
        self.kind = kind
        self.action = action
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous) }

    public var body: some View {
        Button(action: action) {
            switch kind {
            case let .primary(glyphColor):
                row(spacing: 10, glyphColor: glyphColor, textColor: .white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .background(.black, in: shape)
                    .contentShape(shape)
            case .secondary:
                row(spacing: 8, glyphColor: CH.onAccent, textColor: CH.onAccent)
                    .padding(.horizontal, 20)
                    .frame(height: 60)
                    .background(Color.black.opacity(0.12), in: shape)
                    .contentShape(shape)
            }
        }
        .buttonStyle(.pressScale)
    }

    private func row(spacing: CGFloat, glyphColor: Color, textColor: Color) -> some View {
        HStack(spacing: spacing) {
            if let glyph {
                GlyphView(glyph, size: glyphSize, color: glyphColor).id(glyph)
            }
            Text(title)
                .geist(17, .semibold, lineHeight: 21)
                .foregroundStyle(textColor)
                .contentTransition(.interpolate)
        }
    }
}

public struct GlassPill: View {
    let glyph: Glyph
    let title: String
    let action: () -> Void

    public init(glyph: Glyph, title: String, action: @escaping () -> Void) {
        self.glyph = glyph
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                GlyphView(glyph, size: 12, color: .white, strokeWidth: 8.0 / 3)
                Text(title)
                    .geist(13, .semibold, lineHeight: 18)
                    .foregroundStyle(Color(hex: "#CFCFCF"))
            }
            .padding(.horizontal, 12)
            .frame(height: 32)
            .background { GlassSurface(shape: Capsule()) }
            .contentShape(Capsule())
        }
        .buttonStyle(.pressScale)
    }
}

public struct ChevronPill: View {
    let title: String
    let action: () -> Void

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title).geist(14, .semibold, lineHeight: 18).frame(height: 18).foregroundStyle(ChartColor.rowName)
                SmallChevron()
            }
            .padding(.horizontal, 18)
            .frame(height: 44)
            .background(ChartColor.track, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.pressScale)
    }
}
