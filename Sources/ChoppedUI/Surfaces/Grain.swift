import SwiftUI

extension EnvironmentValues {
    @Entry public var surfaceGrain: Double = 0
}

public struct GrainOverlay: View {
    @Environment(\.surfaceGrain) private var amount

    public init() {}

    public var body: some View {
        if amount > 0, let tile = GrainTile.image {
            Image(decorative: tile, scale: GrainTile.scale)
                .resizable(resizingMode: .tile)
                .blendMode(.overlay)
                .opacity(amount)
                .allowsHitTesting(false)
        }
    }
}

enum GrainTile {
    static let side = 256
    static let scale: CGFloat = 2

    static let image: CGImage? = {
        var state: UInt64 = 0x9E37_79B9_7F4A_7C15
        func random() -> Double {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return Double(state % 1_000) / 999
        }
        let pixels = (0..<side * side).map { _ in UInt8((random() + random()) / 2 * 255) }
        guard let data = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        return CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: side, space: CGColorSpaceCreateDeviceGray(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: data, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }()
}

extension View {
    public func grainedBackground(_ color: Color, in shape: some Shape) -> some View {
        background { shape.fill(color).overlay { GrainOverlay().clipShape(shape) } }
    }
}
