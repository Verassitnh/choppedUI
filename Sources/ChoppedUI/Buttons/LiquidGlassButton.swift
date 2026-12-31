import SwiftUI

public struct LiquidGlassButton: View {
    let glyph: Glyph
    let size: CGFloat
    let glyphSize: CGFloat
    let action: () -> Void

    public init(glyph: Glyph, size: CGFloat = 44, glyphSize: CGFloat = 18, action: @escaping () -> Void) {
        self.glyph = glyph
        self.size = size
        self.glyphSize = glyphSize
        self.action = action
    }

    public var body: some View {
        if #available(iOS 26.0, *) {
            Button(action: action) {
                GlyphView(glyph, size: glyphSize, color: .white)
                    .frame(width: size, height: size)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
        } else {
            GlassCircleButton(glyph: glyph, size: size, glyphSize: glyphSize, action: action)
        }
    }
}
