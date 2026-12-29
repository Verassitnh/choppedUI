import SwiftUI

public struct EmptyState: View {
    let title: String
    let message: String

    public init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    public var body: some View {
        VStack(spacing: 14) {
            Text(title)
                .geist(17, .semibold, tracking: -0.01, lineHeight: 22)
                .foregroundStyle(CH.text)
            Text(message)
                .geist(13, .medium, lineHeight: 17)
                .foregroundStyle(CH.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}
