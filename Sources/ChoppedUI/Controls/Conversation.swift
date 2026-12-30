import SwiftUI

public struct ChatBubble: View {
    let text: String

    public init(_ text: String) { self.text = text }

    public var body: some View {
        Text(text)
            .geist(16, .medium, lineHeight: 21)
            .foregroundStyle(CH.text)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(CH.raised, in: UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 22, bottomTrailingRadius: 6, topTrailingRadius: 22, style: .continuous))
            .frame(maxWidth: 290, alignment: .trailing)
            .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

public struct Waveform: View {
    let levels: [Double]
    let accent: Color

    public init(levels: [Double], accent: Color) {
        self.levels = levels
        self.accent = accent
    }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(levels.enumerated()), id: \.offset) { _, level in
                Capsule().fill(accent).frame(width: 3, height: 6 + 22 * min(max(level, 0), 1))
            }
        }
        .frame(height: 28)
        .animation(.easeOut(duration: 0.12), value: levels)
        .accessibilityHidden(true)
    }
}
