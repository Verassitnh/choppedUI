import SwiftUI
import UIKit

public struct ValueWheel: View {
    @Binding var value: Double
    let step: Double
    let stepsPerLabel: Int
    let range: ClosedRange<Double>
    let label: String
    let format: (Double) -> String
    @State private var position: Double
    @State private var dragStart: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let height: CGFloat = 84
    private static let pointsPerStep: CGFloat = 12

    public init(value: Binding<Double>, step: Double, stepsPerLabel: Int, range: ClosedRange<Double>, label: String, format: @escaping (Double) -> String) {
        _value = value
        self.step = step
        self.stepsPerLabel = stepsPerLabel
        self.range = range
        self.label = label
        self.format = format
        _position = State(initialValue: value.wrappedValue)
    }

    static func detent(near position: Double, step: Double, range: ClosedRange<Double>) -> Double {
        let snapped = (position / step).rounded() * step
        return min(max((snapped * 1000).rounded() / 1000, range.lowerBound), range.upperBound)
    }

    @ViewBuilder public var body: some View {
        let position = position
        Canvas { draw(&$0, size: $1, position: position) }
            .frame(height: Self.height)
            .contentShape(Rectangle())
            .gesture(drag)
            .onChange(of: value) { _, new in
                if dragStart == nil { self.position = new }
            }
            .sensoryFeedback(.selection, trigger: value) { _, _ in dragStart != nil }
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(format(value))
            .accessibilityAdjustableAction { direction in
                value = Self.detent(near: value + (direction == .increment ? step : -step), step: step, range: range)
            }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { gesture in
                let start = dragStart ?? position
                dragStart = start
                move(to: start - Double(gesture.translation.width / Self.pointsPerStep) * step)
            }
            .onEnded { gesture in
                let coasted = (dragStart ?? position) - Double(gesture.predictedEndTranslation.width / Self.pointsPerStep) * step
                move(to: reduceMotion ? position : coasted)
                dragStart = nil
                position = value
            }
    }

    private func move(to target: Double) {
        position = min(max(target, range.lowerBound), range.upperBound)
        value = Self.detent(near: position, step: step, range: range)
    }

    private func draw(_ context: inout GraphicsContext, size: CGSize, position: Double) {
        let body = RoundedRectangle(cornerRadius: 22, style: .continuous).path(in: CGRect(origin: .zero, size: size))
        context.fill(body, with: .linearGradient(Gradient(colors: [Color(hex: "#232326"), Color(hex: "#1A1A1D"), Color(hex: "#121214")]),
                                                 startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
        var ticks = context
        ticks.clip(to: body)
        let center = position / step
        let reach = Int(size.width / Self.pointsPerStep / 2) + 2
        for index in (Int(center.rounded()) - reach)...(Int(center.rounded()) + reach) {
            let amount = Double(index) * step
            guard range.contains(amount) else { continue }
            let x = size.width / 2 + CGFloat(Double(index) - center) * Self.pointsPerStep
            let nearness = max(0, 1 - abs(x - size.width / 2) / (size.width / 2))
            let isLabelled = index.isMultiple(of: stepsPerLabel)
            let height: CGFloat = isLabelled ? 26 : 14
            ticks.fill(RoundedRectangle(cornerRadius: 1).path(in: CGRect(x: x - 1, y: 34 - height / 2, width: 2, height: height)),
                       with: .color((isLabelled ? CH.textMuted : CH.textTertiary).opacity(nearness)))
            if isLabelled {
                ticks.draw(Text(format(amount)).font(.geistMono(11)).foregroundColor(CH.textMuted.opacity(min(1, nearness * 1.6))), at: CGPoint(x: x, y: 68))
            }
        }
        context.stroke(body, with: .color(.white.opacity(0.08)), lineWidth: 1)
        context.fill(RoundedRectangle(cornerRadius: 1.5).path(in: CGRect(x: size.width / 2 - 1.5, y: 9, width: 3, height: 50)), with: .color(CH.text))
    }
}
