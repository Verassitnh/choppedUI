import SwiftUI

public struct TrackerColor: Identifiable, Hashable, Sendable {
    public let key: String
    public let accentHex: String
    public let tintHex: String

    public init(key: String, accentHex: String, tintHex: String) {
        self.key = key
        self.accentHex = accentHex
        self.tintHex = tintHex
    }

    public var id: String { key }
    public var accent: Color { Color(hex: accentHex) }
    public var tint: Color { Color(hex: tintHex) }

    public static let blue = TrackerColor(key: "blue", accentHex: "#4A8BE5", tintHex: "#172335")
    public static let orange = TrackerColor(key: "orange", accentHex: "#F7A23A", tintHex: "#362716")
    public static let teal = TrackerColor(key: "teal", accentHex: "#1DB3A6", tintHex: "#0F2A29")
    public static let purple = TrackerColor(key: "purple", accentHex: "#9D68F0", tintHex: "#261D37")
    public static let red = TrackerColor(key: "red", accentHex: "#EF6B6B", tintHex: "#351D1F")
    public static let pink = TrackerColor(key: "pink", accentHex: "#F07EB8", tintHex: "#3A1C2C")
    public static let green = withDerivedTint(key: "green", accentHex: "#7CCB8E")
    public static let yellow = withDerivedTint(key: "yellow", accentHex: "#E9C95A")
    public static let grass = withDerivedTint(key: "grass", accentHex: "#6FD44B")
    public static let breakGreen = withDerivedTint(key: "break", accentHex: "#A3E35B")

    public static let picker: [TrackerColor] = [.blue, .teal, .green, .yellow, .orange, .red, .pink, .purple]

    public static func forHex(_ hex: String) -> TrackerColor {
        let normalized = normalize(hex)
        return picker.first { $0.accentHex == normalized } ?? withDerivedTint(key: normalized, accentHex: normalized)
    }

    public static func normalize(_ hex: String) -> String {
        "#" + hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")).uppercased()
    }

    private static func withDerivedTint(key: String, accentHex: String) -> TrackerColor {
        TrackerColor(key: key, accentHex: accentHex, tintHex: derivedTint(accentHex))
    }

    static func derivedTint(_ hex: String) -> String {
        let accentShare = 0.19, backgroundLevel = 12.0
        let value = UInt64(hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")), radix: 16) ?? 0
        func blend(_ channel: UInt64) -> Int {
            Int((Double(channel) * accentShare + backgroundLevel * (1 - accentShare)).rounded())
        }
        return String(format: "#%02X%02X%02X", blend((value >> 16) & 0xFF), blend((value >> 8) & 0xFF), blend(value & 0xFF))
    }
}
