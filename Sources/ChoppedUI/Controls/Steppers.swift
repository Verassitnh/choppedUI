import SwiftUI

public struct StepperAction {
    let label: String
    let isEnabled: Bool
    let perform: () -> Void

    public init(_ label: String, isEnabled: Bool, perform: @escaping () -> Void) {
        self.label = label
        self.isEnabled = isEnabled
        self.perform = perform
    }
}

public struct ReadoutStepper: View {
    let value: String
    let decrease: StepperAction
    let increase: StepperAction

    public init(value: String, decrease: StepperAction, increase: StepperAction) {
        self.value = value
        self.decrease = decrease
        self.increase = increase
    }

    public var body: some View {
        HStack {
            LargeReadout(value)
            Spacer()
            HStack(spacing: 10) {
                button(.minus, decrease)
                button(.plus, increase)
            }
        }
    }

    private func button(_ glyph: Glyph, _ action: StepperAction) -> some View {
        CircleIconButton(glyph: glyph, glyphSize: 14, action: action.perform)
            .disabled(!action.isEnabled)
            .accessibilityLabel(action.label)
    }
}

public struct InlineStepper: View {
    let value: String
    let decrease: StepperAction
    let increase: StepperAction

    public init(value: String, decrease: StepperAction, increase: StepperAction) {
        self.value = value
        self.decrease = decrease
        self.increase = increase
    }

    public var body: some View {
        HStack(spacing: 10) {
            button(.minus, decrease)
            Text(value)
                .geistMono(17, .medium, tracking: -0.03, lineHeight: 22)
                .foregroundStyle(CH.text)
                .contentTransition(.numericText())
                .animation(.snappy, value: value)
                .frame(minWidth: 52)
            button(.plus, increase)
        }
        .accessibilityElement(children: .contain)
        .accessibilityValue(value)
    }

    private func button(_ glyph: Glyph, _ action: StepperAction) -> some View {
        CircleIconButton(glyph: glyph, size: 34, glyphSize: 12, background: CH.control, action: action.perform)
            .disabled(!action.isEnabled)
            .opacity(action.isEnabled ? 1 : 0.35)
            .accessibilityLabel(action.label)
    }
}

struct LargeReadout: View {
    let value: String

    init(_ value: String) { self.value = value }

    var body: some View {
        Text(value)
            .geistMono(36, .medium, tracking: -0.04, lineHeight: 40)
            .foregroundStyle(CH.text)
            .contentTransition(.numericText())
    }
}

public struct DurationReadout: View {
    let seconds: TimeInterval

    public init(seconds: TimeInterval) { self.seconds = seconds }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabelText("Duration")
            LargeReadout(Fmt.hm(seconds))
                .animation(.snappy, value: Int(seconds / 60))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
