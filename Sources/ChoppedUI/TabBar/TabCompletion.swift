import SwiftUI
import UIKit

public struct TabCompletion: Hashable, Sendable {
    public enum Mark: Hashable, Sendable { case check, cross }

    public static let none = TabCompletion(progress: 0)
    public static let duration: TimeInterval = 0.62
    private static let steps = 24

    let progress: Double
    let mark: Mark
    let color: Color

    public init(progress: Double, mark: Mark = .check, color: Color = .white) {
        self.progress = (min(max(progress, 0), 1) * Double(Self.steps)).rounded() / Double(Self.steps)
        self.mark = mark
        self.color = color
    }

    private static let discRadius: CGFloat = 9.4
    private static let checkWidth: CGFloat = 1.9

    @MainActor private static var drawn: [Key: UIImage] = [:]

    private struct Key: Hashable {
        let completion: TabCompletion
        let glyph: TabGlyph
        let isSelected: Bool
    }

    var glyphOpacity: Double { 1 - Self.portion(progress, from: 0, to: 0.3) }
    var checkShown: Double { Self.portion(progress, from: 0.3, to: 0.9) }

    var discScale: Double {
        let t = Self.portion(progress, from: 0, to: 0.6) - 1, overshoot = 1.9
        return progress >= 1 ? 1 : 1 + (overshoot + 1) * t * t * t + overshoot * t * t
    }

    private static func portion(_ progress: Double, from start: Double, to end: Double) -> Double { min(max((progress - start) / (end - start), 0), 1) }

    @MainActor
    func uiImage(replacing glyph: TabGlyph, isSelected: Bool) -> UIImage {
        let key = Key(completion: self, glyph: glyph, isSelected: isSelected)
        if let image = Self.drawn[key] { return image }
        let before = glyph.uiImage(isSelected: isSelected).withTintColor(.white, renderingMode: .alwaysOriginal)
        let format = UIGraphicsImageRendererFormat.preferred()
        format.scale = 3
        let side = TabGlyph.pointSize
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { renderer in
            if glyphOpacity > 0 { before.draw(at: .zero, blendMode: .normal, alpha: glyphOpacity) }
            let context = renderer.cgContext, scale = side / TabGlyph.gridSize, radius = Self.discRadius * max(0, discScale)
            context.scaleBy(x: scale, y: scale)
            context.setFillColor(UIColor(color).cgColor)
            context.fillEllipse(in: CGRect(x: 12 - radius, y: 12 - radius, width: 2 * radius, height: 2 * radius))
            guard checkShown > 0 else { return }
            context.setBlendMode(.clear)
            context.setLineWidth(Self.checkWidth)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.addPath(SVGPath.parse(mark == .check ? TabGlyph.tick : TabGlyph.cross).trimmedPath(from: 0, to: checkShown).cgPath)
            context.strokePath()
        }.withRenderingMode(.alwaysOriginal)
        Self.drawn[key] = image
        return image
    }
}
