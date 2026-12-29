import SwiftUI

struct GlyphShape: Shape {
    let glyph: Glyph
    var filledOnly = false

    func path(in rect: CGRect) -> Path {
        let spec = glyph.spec
        let s = min(rect.width / spec.viewBox.width, rect.height / spec.viewBox.height)
        let dx = rect.minX + (rect.width - spec.viewBox.width * s) / 2
        let dy = rect.minY + (rect.height - spec.viewBox.height * s) / 2
        return spec.path(filledOnly: filledOnly)
            .applying(CGAffineTransform(a: s, b: 0, c: 0, d: s, tx: dx, ty: dy))
    }
}

public struct GlyphView: View {
    let glyph: Glyph
    let size: CGFloat
    let color: Color
    let strokeWidth: CGFloat?

    public init(_ glyph: Glyph, size: CGFloat = 18, color: Color = .black, strokeWidth: CGFloat? = nil) {
        self.glyph = glyph
        self.size = size
        self.color = color
        self.strokeWidth = strokeWidth
    }

    public var body: some View {
        let spec = glyph.spec
        let scale = size / spec.viewBox.width
        let height = spec.viewBox.height * scale
        ZStack {
            if spec.fill {
                GlyphShape(glyph: glyph).fill(color)
            } else {
                GlyphShape(glyph: glyph)
                    .stroke(color, style: StrokeStyle(lineWidth: (strokeWidth ?? spec.strokeWidth) * scale,
                                                      lineCap: .round, lineJoin: .round))
                GlyphShape(glyph: glyph, filledOnly: true).fill(color)
            }
        }
        .frame(width: size, height: height)
    }
}
