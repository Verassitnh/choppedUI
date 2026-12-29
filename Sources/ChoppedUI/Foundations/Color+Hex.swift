import SwiftUI

extension Color {
    public init(hex: String) {
        let c = HexColor(hex)
        self.init(.sRGB, red: c.red, green: c.green, blue: c.blue, opacity: c.opacity)
    }

    static func mix(_ from: String, _ to: String, _ amount: Double) -> Color {
        let a = HexColor(from), b = HexColor(to), t = min(1, max(0, amount))
        return Color(.sRGB, red: a.red + (b.red - a.red) * t,
                     green: a.green + (b.green - a.green) * t,
                     blue: a.blue + (b.blue - a.blue) * t)
    }
}

struct HexColor: Equatable {
    let red, green, blue, opacity: Double

    init(_ hex: String) {
        let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = UInt64(digits, radix: 16) ?? 0
        let hasAlpha = digits.count == 8
        let rgb = hasAlpha ? value >> 8 : value
        red = Double((rgb >> 16) & 0xFF) / 255
        green = Double((rgb >> 8) & 0xFF) / 255
        blue = Double(rgb & 0xFF) / 255
        opacity = hasAlpha ? Double(value & 0xFF) / 255 : 1
    }
}
