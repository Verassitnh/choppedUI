import SwiftUI

public struct SheetGrabber: View {
    let color: Color

    public init(color: Color = CH.pastMid) { self.color = color }

    public static var onAccent: SheetGrabber { SheetGrabber(color: .black.opacity(0.25)) }

    public var body: some View {
        Capsule().fill(color).frame(width: 40, height: 5)
    }
}

public struct SheetHeader: View {
    public struct Confirmation {
        let label: String
        let accent: Color
        let isEnabled: Bool
        let perform: () -> Void

        public init(_ label: String, accent: Color, isEnabled: Bool = true, perform: @escaping () -> Void) {
            self.label = label
            self.accent = accent
            self.isEnabled = isEnabled
            self.perform = perform
        }
    }

    let title: String?
    let confirmation: Confirmation?
    let close: () -> Void

    public init(title: String? = nil, confirmation: Confirmation? = nil, close: @escaping () -> Void) {
        self.title = title
        self.confirmation = confirmation
        self.close = close
    }

    public var body: some View {
        ZStack {
            if let title {
                Text(title)
                    .geist(17, .semibold, tracking: -0.01, lineHeight: 22)
                    .foregroundStyle(CH.text)
            }
            HStack {
                if let confirmation {
                    closeButton("Cancel")
                    Spacer()
                    confirmButton(confirmation)
                } else {
                    Spacer()
                    closeButton("Close")
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    private func closeButton(_ label: String) -> some View {
        CircleIconButton(glyph: .close, background: CH.control, action: close)
            .accessibilityLabel(label)
    }

    private func confirmButton(_ confirmation: Confirmation) -> some View {
        CircleIconButton(glyph: .check, glyphSize: 16, background: confirmation.accent, foreground: .black,
                         action: confirmation.perform)
            .opacity(confirmation.isEnabled ? 1 : 0.35)
            .disabled(!confirmation.isEnabled)
            .accessibilityLabel(confirmation.label)
    }
}

public struct SheetHeading: View {
    let eyebrow: String
    let title: String
    let message: String

    public init(eyebrow: String, title: String, message: String) {
        self.eyebrow = eyebrow
        self.title = title
        self.message = message
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabelText(eyebrow)
            Text(title)
                .geist(30, .semibold, tracking: -0.03, lineHeight: 34)
                .foregroundStyle(CH.text)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .geist(16, .medium, lineHeight: 22)
                .foregroundStyle(CH.textSecondary)
        }
    }
}

public struct FeatureRow: View {
    let glyph: Glyph
    let color: TrackerColor
    let title: String
    let detail: String

    public init(glyph: Glyph, color: TrackerColor, title: String, detail: String) {
        self.glyph = glyph
        self.color = color
        self.title = title
        self.detail = detail
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 14) {
            IconTile(glyph: glyph, foreground: color.accent, background: color.accent.opacity(0.16))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).geist(16, .semibold, lineHeight: 20).foregroundStyle(CH.text)
                Text(detail).geist(14, .medium, lineHeight: 19).foregroundStyle(CH.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension View {
    public func choppedSheet() -> some View {
        background(CH.sheet)
            .presentationBackground(CH.sheet)
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(30)
    }
}
