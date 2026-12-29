import SwiftUI

struct GlyphSpec {
    enum Element {
        case path(String)
        case circle(CGFloat, CGFloat, CGFloat)
        case dot(CGFloat, CGFloat, CGFloat)
        case rect(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)
    }

    var viewBox = CGSize(width: 24, height: 24)
    var strokeWidth: CGFloat = 2
    var fill = false
    let elements: [Element]

    init(viewBox: CGSize = CGSize(width: 24, height: 24), strokeWidth: CGFloat = 2, fill: Bool = false, _ elements: [Element]) {
        self.viewBox = viewBox
        self.strokeWidth = strokeWidth
        self.fill = fill
        self.elements = elements
    }

    func path(filledOnly: Bool = false) -> Path {
        var p = Path()
        for element in elements {
            switch element {
            case .path(let d) where !filledOnly || fill: p.addPath(SVGPath.parse(d))
            case .circle(let cx, let cy, let r) where !filledOnly:
                p.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r))
            case .dot(let cx, let cy, let r):
                p.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r))
            case .rect(let x, let y, let w, let h, let rx) where !filledOnly:
                p.addRoundedRect(in: CGRect(x: x, y: y, width: w, height: h), cornerSize: CGSize(width: rx, height: rx))
            default: break
            }
        }
        return p
    }
}
