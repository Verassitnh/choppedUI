import SwiftUI

extension EnvironmentValues {
    @Entry public var hasReadableSecondaryText = false
}

public struct ReadableTextStyle: ShapeStyle {
    let usual: Color
    let readable: Color

    public func resolve(in environment: EnvironmentValues) -> Color { environment.hasReadableSecondaryText ? readable : usual }
}

extension ShapeStyle where Self == ReadableTextStyle {
    public static var secondaryOnAccent: ReadableTextStyle { ReadableTextStyle(usual: CH.onAccentSecondary, readable: .black.opacity(0.8)) }
    static var sectionLabel: ReadableTextStyle { ReadableTextStyle(usual: CH.textTertiary, readable: CH.textSecondary) }
    static func unselected(_ usual: Color) -> ReadableTextStyle { ReadableTextStyle(usual: usual, readable: CH.textSecondary) }
}
