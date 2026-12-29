import SwiftUI

public struct GlassCircleButton: View {
    let glyph: Glyph
    let size: CGFloat
    let glyphSize: CGFloat
    let action: (() -> Void)?

    public init(glyph: Glyph = .plus, size: CGFloat = 44, glyphSize: CGFloat = 16, action: (() -> Void)? = nil) {
        self.glyph = glyph
        self.size = size
        self.glyphSize = glyphSize
        self.action = action
    }

    public var body: some View {
        OptionalButton(action: action) {
            GlassSurface(shape: Circle())
                .frame(width: size, height: size)
                .overlay { GlyphView(glyph, size: glyphSize, color: .white) }
                .contentShape(Circle())
        }
    }
}

public struct GlassStopButton: View {
    let action: () -> Void

    public init(action: @escaping () -> Void) { self.action = action }

    public var body: some View {
        Button(action: action) {
            GlassSurface(shape: Circle())
                .frame(width: 44, height: 44)
                .overlay {
                    RoundedRectangle(cornerRadius: 3.5, style: .continuous).fill(CH.alert)
                        .frame(width: 14, height: 14)
                }
                .contentShape(Circle())
        }
        .buttonStyle(.pressScale)
        .accessibilityLabel("Clock out")
    }
}

public struct CircleIconButton: View {
    let glyph: Glyph
    let size: CGFloat
    let glyphSize: CGFloat
    let background: Color
    let foreground: Color
    let action: (() -> Void)?

    public init(glyph: Glyph, size: CGFloat = 44, glyphSize: CGFloat = 13, background: Color = CH.raised,
                foreground: Color = .white, action: (() -> Void)? = nil) {
        self.glyph = glyph
        self.size = size
        self.glyphSize = glyphSize
        self.background = background
        self.foreground = foreground
        self.action = action
    }

    public var body: some View {
        OptionalButton(action: action) {
            Circle().fill(background)
                .frame(width: size, height: size)
                .overlay { GlyphView(glyph, size: glyphSize, color: foreground) }
                .contentShape(Circle())
        }
    }
}

public struct BackButton: View {
    let action: () -> Void

    public init(action: @escaping () -> Void) { self.action = action }

    public var body: some View {
        Button(action: action) {
            Circle().fill(Color.white.opacity(0x14 / 255))
                .frame(width: 44, height: 44)
                .overlay { BackChevron() }
                .contentShape(Circle())
        }
        .buttonStyle(.pressScale)
        .accessibilityLabel("Back")
    }
}
