import SwiftUI

public enum Motion {
    public static let spring = Animation.spring(response: 0.35, dampingFraction: 0.85)
    public static let grow = Animation.easeOut(duration: 0.45)
}

public enum CardMotion {
    public static let resize = Animation.timingCurve(0.22, 1, 0.36, 1, duration: 0.4)
    public static let successLead: TimeInterval = 0.42
    static let swap = Animation.easeInOut(duration: 0.25)
    static let textSwap = Animation.easeInOut(duration: 0.15)
    static let check = Animation.easeInOut(duration: 0.5)
    static let checkPop = Animation.timingCurve(0.34, 1.36, 0.64, 1, duration: 0.5)
}

struct BlurSwap: ViewModifier {
    let active: Bool
    let dy: CGFloat

    func body(content: Content) -> some View {
        content
            .opacity(active ? 0 : 1)
            .blur(radius: active ? 2 : 0)
            .offset(y: active ? dy : 0)
    }
}

extension AnyTransition {
    static func blurSwap(dy: CGFloat = 4) -> AnyTransition {
        .modifier(active: BlurSwap(active: true, dy: dy), identity: BlurSwap(active: false, dy: dy))
    }

    static var blurSwapUp: AnyTransition {
        .asymmetric(insertion: .blurSwap(dy: 4), removal: .blurSwap(dy: -4))
    }

    static var cardContent: AnyTransition {
        .asymmetric(insertion: .blurSwap().animation(.easeInOut(duration: 0.25).delay(0.08)),
                    removal: .blurSwap().animation(.easeInOut(duration: 0.15)))
    }
}

struct CardBump: ViewModifier {
    let trigger: Int

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: 1.0, trigger: trigger) { view, scale in
            view.scaleEffect(scale)
        } keyframes: { _ in
            CubicKeyframe(0.97, duration: 0.1225)
            CubicKeyframe(1.0105, duration: 0.1225)
            CubicKeyframe(1, duration: 0.105)
        }
    }
}

extension View {
    public func cardBump(trigger: Int) -> some View { modifier(CardBump(trigger: trigger)) }

    public func numericMorph() -> some View { contentTransition(.numericText()) }
}
