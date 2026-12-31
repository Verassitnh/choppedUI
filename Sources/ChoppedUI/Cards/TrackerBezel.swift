import SwiftUI

public struct TrackerBezel<Inner: View, Footer: View>: View {
    let tint: Color
    let accent: Color
    let bottomPadding: CGFloat
    let spacing: CGFloat
    let inner: Inner
    let footer: Footer

    init(tint: Color, accent: Color, @ViewBuilder inner: () -> Inner, @ViewBuilder footer: () -> Footer) {
        self.tint = tint
        self.accent = accent
        bottomPadding = 12
        spacing = 10
        self.inner = inner()
        self.footer = footer()
    }

    public init(color: TrackerColor, @ViewBuilder inner: () -> Inner, @ViewBuilder footer: () -> Footer) {
        self.init(tint: color.tint, accent: color.accent, inner: inner, footer: footer)
    }

    public var body: some View {
        VStack(spacing: spacing) {
            inner
                .frame(maxWidth: .infinity, alignment: .leading)
                .grainedBackground(accent, in: TrackerCardShape.inner)
            footer.padding(EdgeInsets(top: 0, leading: 19, bottom: 0, trailing: 17))
        }
        .padding(EdgeInsets(top: 5, leading: 5, bottom: bottomPadding, trailing: 5))
        .background(tint, in: TrackerCardShape.outer)
    }
}

extension TrackerBezel where Footer == EmptyView {
    public init(color: TrackerColor, @ViewBuilder inner: () -> Inner) {
        tint = color.tint
        accent = color.accent
        bottomPadding = 5
        spacing = 0
        self.inner = inner()
        footer = EmptyView()
    }
}

public enum TrackerCardShape {
    public static var outer: RoundedRectangle { RoundedRectangle(cornerRadius: 26, style: .continuous) }
    static var inner: RoundedRectangle { RoundedRectangle(cornerRadius: 21, style: .continuous) }
}
