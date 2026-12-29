import SwiftUI

public struct IconTile: View {
    let glyph: Glyph
    let size: CGFloat
    let radius: CGFloat
    let glyphSize: CGFloat
    let foreground: Color
    let background: Color
    let animatesGlyphChange: Bool

    public init(glyph: Glyph, size: CGFloat = 36, radius: CGFloat = 11, glyphSize: CGFloat = 18,
                foreground: Color = CH.onAccent, background: Color = CH.iconTileFill,
                animatesGlyphChange: Bool = false) {
        self.glyph = glyph
        self.size = size
        self.radius = radius
        self.glyphSize = glyphSize
        self.foreground = foreground
        self.background = background
        self.animatesGlyphChange = animatesGlyphChange
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(background)
            .frame(width: size, height: size)
            .overlay {
                let view = GlyphView(glyph, size: glyphSize, color: foreground)
                if animatesGlyphChange {
                    view.id(glyph).transition(.scale(scale: 0.6).combined(with: .opacity))
                } else {
                    view
                }
            }
    }
}
