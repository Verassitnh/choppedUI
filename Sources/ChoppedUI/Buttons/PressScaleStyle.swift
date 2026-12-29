import SwiftUI

public struct PressScaleStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let scale: CGFloat

    public init(scale: CGFloat = 0.96) { self.scale = scale }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? scale : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PressScaleStyle {
    public static var pressScale: PressScaleStyle { PressScaleStyle() }
    public static var cardPress: PressScaleStyle { PressScaleStyle(scale: 0.98) }
}

struct OptionalButton<Label: View>: View {
    let action: (() -> Void)?
    @ViewBuilder let label: Label

    var body: some View {
        if let action {
            Button(action: action) { label }.buttonStyle(.pressScale)
        } else {
            label
        }
    }
}
