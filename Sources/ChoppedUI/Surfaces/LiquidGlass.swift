import SwiftUI

extension View {
    @ViewBuilder public func liquidGlass(in shape: some InsettableShape) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular, in: shape)
        } else {
            background { GlassSurface(shape: shape) }
        }
    }
}
