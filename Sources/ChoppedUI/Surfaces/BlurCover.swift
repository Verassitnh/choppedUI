import SwiftUI
import UIKit

public struct BlurCover: UIViewRepresentable {
    let amount: CGFloat

    public init(amount: CGFloat) { self.amount = amount }

    public func makeUIView(context: Context) -> PartialBlurView { PartialBlurView() }
    public func updateUIView(_ view: PartialBlurView, context: Context) { view.show(amount) }
    public static func dismantleUIView(_ view: PartialBlurView, coordinator: ()) { view.stop() }

    public final class PartialBlurView: UIVisualEffectView {
        private var animator: UIViewPropertyAnimator?
        private static let strongest: CGFloat = 0.999

        init() {
            super.init(effect: nil)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

        public override func didMoveToWindow() {
            super.didMoveToWindow()
            let shown = animator?.fractionComplete ?? 0
            stop()
            if window != nil, shown > 0 { show(shown) }
        }

        func show(_ amount: CGFloat) {
            guard amount > 0 else { return stop() }
            if animator == nil {
                effect = nil
                let animator = UIViewPropertyAnimator(duration: 1, curve: .linear) { [weak self] in self?.effect = UIBlurEffect(style: .systemUltraThinMaterialDark) }
                animator.pausesOnCompletion = true
                self.animator = animator
            }
            animator?.fractionComplete = min(amount, Self.strongest)
        }

        func stop() {
            animator?.stopAnimation(true)
            animator = nil
            effect = nil
        }
    }
}
