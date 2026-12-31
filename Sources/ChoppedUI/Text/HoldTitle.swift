import SwiftUI

public struct HoldTitle: View {
    let name: String
    let hidden: String
    let isRevealed: Bool
    let size: CGFloat
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ name: String, hidden: String, isRevealed: Bool, size: CGFloat = 20, color: Color = CH.text) {
        self.name = name
        self.hidden = hidden
        self.isRevealed = isRevealed
        self.size = size
        self.color = color
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            line(name, isShown: !isRevealed, awayOffset: -4)
            line(hidden, isShown: isRevealed, awayOffset: 4)
        }
        .animation(.easeInOut(duration: 0.3), value: isRevealed)
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(hidden)
        .accessibilityAddTraits(.isHeader)
    }

    private func line(_ text: String, isShown: Bool, awayOffset: CGFloat) -> some View {
        Text(text)
            .geist(size, .semibold, tracking: -0.02, lineHeight: size * 1.3)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .opacity(isShown ? 1 : 0)
            .blur(radius: isShown || reduceMotion ? 0 : 4)
            .offset(y: isShown || reduceMotion ? 0 : awayOffset)
    }
}

public struct HoldArea: View {
    @Binding var isHeld: Bool

    public init(isHeld: Binding<Bool>) { _isHeld = isHeld }

    public var body: some View {
        Button {} label: { Color.clear.contentShape(Rectangle()) }
            .buttonStyle(HoldStyle(isHeld: $isHeld))
            .accessibilityHidden(true)
    }
}

private struct HoldStyle: ButtonStyle {
    @Binding var isHeld: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label.onChange(of: configuration.isPressed) { _, isPressed in isHeld = isPressed }
    }
}
