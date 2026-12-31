import SwiftUI
import UIKit

public struct TabGlyph: Hashable, Sendable {
    public enum VisitMotion: Hashable, Sendable { case drop, swing, pop, grow }

    static let gridSize: CGFloat = 24
    static let pointSize: CGFloat = 26
    static let strokeWidth: CGFloat = 1.5

    let outline: String
    let solid: String
    let cutout: String
    let motion: VisitMotion

    public init(outline: String, solid: String, cutout: String = "", motion: VisitMotion) {
        self.outline = outline
        self.solid = solid
        self.cutout = cutout
        self.motion = motion
    }

    @MainActor
    public func image(isSelected: Bool) -> Image { Image(uiImage: uiImage(isSelected: isSelected)) }

    @MainActor
    public func image(isSelected: Bool, completion: TabCompletion) -> Image {
        completion.progress > 0 ? Image(uiImage: completion.uiImage(replacing: self, isSelected: isSelected)) : image(isSelected: isSelected)
    }

    @MainActor private static var drawn: [Key: UIImage] = [:]

    private struct Key: Hashable {
        let glyph: TabGlyph
        let isSelected: Bool
    }

    @MainActor
    func uiImage(isSelected: Bool) -> UIImage {
        let key = Key(glyph: self, isSelected: isSelected)
        if let image = Self.drawn[key] { return image }
        let image = draw(isSelected: isSelected)
        Self.drawn[key] = image
        return image
    }

    private func draw(isSelected: Bool) -> UIImage {
        let format = UIGraphicsImageRendererFormat.preferred()
        format.scale = 3
        return UIGraphicsImageRenderer(size: CGSize(width: Self.pointSize, height: Self.pointSize), format: format).image { renderer in
            let context = renderer.cgContext, scale = Self.pointSize / Self.gridSize
            context.scaleBy(x: scale, y: scale)
            context.setLineWidth(Self.strokeWidth / scale)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            if isSelected {
                context.addPath(SVGPath.parse(solid).cgPath)
                context.fillPath()
            }
            context.addPath(SVGPath.parse(outline).cgPath)
            context.strokePath()
            guard isSelected, !cutout.isEmpty else { return }
            context.setBlendMode(.clear)
            context.addPath(SVGPath.parse(cutout).cgPath)
            context.strokePath()
        }.withRenderingMode(.alwaysTemplate)
    }
}

extension TabGlyph {
    private static let page = "M7.2 5.2H16.8C18.57 5.2 20 6.63 20 8.4V16.6C20 18.37 18.57 19.8 16.8 19.8H7.2C5.43 19.8 4 18.37 4 16.6V8.4C4 6.63 5.43 5.2 7.2 5.2Z"
    private static let sack = "M6.7 8.4H17.3C18 8.4 18.6 8.93 18.68 9.63L19.5 17.1C19.66 18.55 18.53 19.8 17.07 19.8H6.93C5.47 19.8 4.34 18.55 4.5 17.1L5.32 9.63C5.4 8.93 6 8.4 6.7 8.4Z"
    private static let dish = "M3.8 11.2H20.2C20.2 14.9 17.9 18 14.6 19.4H9.4C6.1 18 3.8 14.9 3.8 11.2Z"
    private static let speech = "M7.6 4.6H16.4C18.61 4.6 20.4 6.39 20.4 8.6V13.6C20.4 15.81 18.61 17.6 16.4 17.6H12.2L8.3 20.3C7.77 20.67 7.1 20.29 7.1 19.64V17.57C5.13 17.33 3.6 15.64 3.6 13.6V8.6C3.6 6.39 5.39 4.6 7.6 4.6Z"
    private static let ring = "M12 3.8C16.53 3.8 20.2 7.47 20.2 12C20.2 16.53 16.53 20.2 12 20.2C7.47 20.2 3.8 16.53 3.8 12C3.8 7.47 7.47 3.8 12 3.8Z"
    private static let bullseye = "M12 8.6C13.88 8.6 15.4 10.12 15.4 12C15.4 13.88 13.88 15.4 12 15.4C10.12 15.4 8.6 13.88 8.6 12C8.6 10.12 10.12 8.6 12 8.6Z"
    static let cross = "M9 9L15 15M15 9L9 15"
    static let tick = "M8.6 12.3L11 14.7L15.6 9.6"
    private static let columns = column(x: 3.8, top: 13.8) + column(x: 10.1, top: 9.2) + column(x: 16.4, top: 4.6)

    private static func column(x: Double, top: Double) -> String {
        let right = x + 3.8, bottom = 19.6, radius = 1.3
        return "M\(x + radius) \(top)H\(right - radius)Q\(right) \(top) \(right) \(top + radius)V\(bottom - radius)Q\(right) \(bottom) \(right - radius) \(bottom)H\(x + radius)Q\(x) \(bottom) \(x) \(bottom - radius)V\(top + radius)Q\(x) \(top) \(x + radius) \(top)Z"
    }

    public static let calendar = TabGlyph(outline: page + "M4 10H20M8.4 3.4V6.4M15.6 3.4V6.4", solid: page, cutout: "M5.4 10H18.6", motion: .drop)
    public static let bag = TabGlyph(outline: sack + "M8.7 8.4V7.5C8.7 5.68 10.18 4.2 12 4.2C13.82 4.2 15.3 5.68 15.3 7.5V8.4", solid: sack, motion: .swing)
    public static let bowl = TabGlyph(outline: dish + "M9.6 8C8.7 7 10.5 6 9.6 4.8M14.4 8C13.5 7 15.3 6 14.4 4.8", solid: dish, motion: .swing)
    public static let bars = TabGlyph(outline: columns, solid: columns, motion: .grow)
    public static let bubble = TabGlyph(outline: speech, solid: speech, cutout: "M9 10H15M9 13.2H12.8", motion: .pop)
    public static let checkCircle = TabGlyph(outline: ring + tick, solid: ring, cutout: tick, motion: .pop)
    public static let target = TabGlyph(outline: ring + bullseye, solid: ring, cutout: bullseye, motion: .pop)
    public static let plus = TabGlyph(outline: "M12 5V19M5 12H19", solid: "", motion: .pop)
}
