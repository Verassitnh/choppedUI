import SwiftUI
import UIKit

public struct GlassSurface<S: InsettableShape>: View {
    let shape: S

    public init(shape: S) { self.shape = shape }

    public var body: some View {
        UntintedBackdropBlur()
            .clipShape(shape)
            .overlay(shape.fill(CH.glassFill))
            .overlay(shape.strokeBorder(CH.glassStroke, lineWidth: 1))
            .overlay(InsetTopHighlight(shape: shape.inset(by: 1), color: CH.glassHighlight))
    }
}

private struct InsetTopHighlight<S: Shape>: View {
    let shape: S
    let color: Color

    var body: some View {
        shape.fill(color)
            .mask {
                Rectangle()
                    .overlay(shape.offset(y: 1).blendMode(.destinationOut))
                    .compositingGroup()
            }
            .clipShape(shape)
            .allowsHitTesting(false)
    }
}

private struct UntintedBackdropBlur: UIViewRepresentable {
    func makeUIView(context: Context) -> BlurView { BlurView() }
    func updateUIView(_ uiView: BlurView, context: Context) {}

    final class BlurView: UIVisualEffectView {
        init() {
            super.init(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

        override func layoutSubviews() {
            super.layoutSubviews()
            subviews.forEach(removeMaterialTint)
        }

        private func removeMaterialTint(from view: UIView) {
            let name = String(describing: type(of: view))
            if name.contains("Backdrop"), let filters = view.layer.filters, filters.count > 1 {
                view.layer.filters = filters.filter { String(describing: $0).contains("gaussianBlur") }
            } else if name.contains("VisualEffectSubview") {
                view.backgroundColor = .clear
            }
        }
    }
}
