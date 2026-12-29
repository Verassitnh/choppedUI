import SwiftUI

public struct FormGroup<Content: View>: View {
    let content: Content

    public init(@ViewBuilder content: () -> Content) { self.content = content() }

    public var body: some View {
        VStack(spacing: 0) { content }
            .padding(.horizontal, 16)
            .background(CH.raised, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

public struct FormRow<Trailing: View>: View {
    let title: String
    let minHeight: CGFloat
    let trailing: Trailing

    public init(_ title: String, minHeight: CGFloat = 58, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.minHeight = minHeight
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .geist(16, .medium, lineHeight: 20)
                .foregroundStyle(CH.rowLabel)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .frame(minHeight: minHeight)
    }
}

public struct FormToggleRow: View {
    let title: String
    let minHeight: CGFloat
    @Binding var isOn: Bool

    public init(_ title: String, isOn: Binding<Bool>, minHeight: CGFloat = 58) {
        self.title = title
        self.minHeight = minHeight
        _isOn = isOn
    }

    public var body: some View {
        FormRow(title, minHeight: minHeight) {
            Toggle(title, isOn: $isOn).labelsHidden()
        }
    }
}

public struct FormButtonRow: View {
    let title: String
    let color: Color
    let action: () -> Void

    public init(_ title: String, color: Color = CH.text, action: @escaping () -> Void) {
        self.title = title
        self.color = color
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .geist(16, .medium, lineHeight: 20)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

public struct FormSectionTitle: View {
    let title: String
    let topPadding: CGFloat

    public init(_ title: String, topPadding: CGFloat = 28) {
        self.title = title
        self.topPadding = topPadding
    }

    public var body: some View {
        SectionLabelText(title)
            .padding(.horizontal, 24)
            .padding(.top, topPadding)
            .padding(.bottom, 10)
    }
}

public struct FormNote: View {
    let text: String

    public init(_ text: String) { self.text = text }

    public var body: some View {
        Text(text)
            .geist(13, .medium, lineHeight: 18)
            .foregroundStyle(CH.textSecondary)
            .padding(.horizontal, 24)
            .padding(.top, 12)
    }
}
