import CoreText
import SwiftUI
import UIKit

public enum GeistWeight: Sendable {
    case regular, medium, semibold, bold

    var sans: String { "Geist-\(suffix)" }
    var mono: String { "GeistMono-\(suffix)" }

    private var suffix: String {
        switch self {
        case .regular: "Regular"
        case .medium: "Medium"
        case .semibold: "SemiBold"
        case .bold: "Bold"
        }
    }
}

public enum GeistFont {
    static let pixel = "GeistPixel-Square"

    public static let allPostScriptNames: [String] = [
        "Geist-Regular", "Geist-Medium", "Geist-SemiBold", "Geist-Bold",
        "GeistMono-Regular", "GeistMono-Medium", "GeistMono-SemiBold", "GeistMono-Bold",
        pixel,
    ]

    public static var missing: [String] {
        registerBundledFonts()
        return allPostScriptNames.filter { UIFont(name: $0, size: 12) == nil }
    }

    public static func registerBundledFonts() { _ = registration }

    private static let registration: Void = {
        for name in allPostScriptNames where UIFont(name: name, size: 12) == nil {
            guard let url = Bundle.module.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()
}

extension Font {
    public static func geist(_ size: CGFloat, _ weight: GeistWeight = .regular) -> Font {
        bundled(weight.sans, size)
    }

    public static func geistMono(_ size: CGFloat, _ weight: GeistWeight = .medium) -> Font {
        bundled(weight.mono, size)
    }

    public static func geistPixel(_ size: CGFloat) -> Font {
        bundled(GeistFont.pixel, size)
    }

    fileprivate static func bundled(_ postScriptName: String, _ size: CGFloat) -> Font {
        GeistFont.registerBundledFonts()
        return .custom(postScriptName, fixedSize: size)
    }
}

struct TypeStyle: ViewModifier {
    let postScriptName: String
    let size: CGFloat
    let trackingInEms: CGFloat
    let lineHeight: CGFloat?

    func body(content: Content) -> some View {
        let font = Font.bundled(postScriptName, size)
        let natural = UIFont(name: postScriptName, size: size)?.lineHeight ?? size * 1.2
        let extraLeading = (lineHeight ?? natural) - natural
        content
            .font(font)
            .tracking(trackingInEms * size)
            .lineSpacing(max(0, extraLeading))
            .padding(.vertical, extraLeading / 2)
    }
}

extension View {
    public func geist(_ size: CGFloat, _ weight: GeistWeight = .regular, tracking: CGFloat = 0, lineHeight: CGFloat? = nil) -> some View {
        modifier(TypeStyle(postScriptName: weight.sans, size: size, trackingInEms: tracking, lineHeight: lineHeight))
    }

    public func geistMono(_ size: CGFloat, _ weight: GeistWeight = .medium, tracking: CGFloat = 0, lineHeight: CGFloat? = nil) -> some View {
        modifier(TypeStyle(postScriptName: weight.mono, size: size, trackingInEms: tracking, lineHeight: lineHeight))
    }

    public func geistPixel(_ size: CGFloat, tracking: CGFloat = 0, lineHeight: CGFloat? = nil) -> some View {
        modifier(TypeStyle(postScriptName: GeistFont.pixel, size: size, trackingInEms: tracking, lineHeight: lineHeight ?? size))
    }
}
