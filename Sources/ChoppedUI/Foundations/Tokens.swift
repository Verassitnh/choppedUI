import SwiftUI

public enum CH {
    public static let bg = Color(hex: "#0C0C0E")
    public static let sheet = Color(hex: "#141416")
    public static let raised = Color(hex: "#1C1C1E")
    public static let control = Color.white.opacity(0.08)

    public static let text = Color(hex: "#F2F2F7")
    public static let textSecondary = Color(hex: "#8E8E93")
    public static let textTertiary = Color(hex: "#6C6C70")
    public static let textMuted = Color(hex: "#AEAEB2")
    public static let rowLabel = Color(hex: "#BDBDBD")

    public static let past = Color(hex: "#26262A")
    public static let pastLight = Color(hex: "#48484C")
    public static let pastMid = Color(hex: "#3A3A3E")

    public static let up = Color(hex: "#39D353")
    public static let destructive = Color(hex: "#EF6B6B")
    public static let alert = Color(hex: "#FF453A")

    public static let onAccent = Color.black
    public static let onAccentSecondary = Color.black.opacity(0.62)
    public static let iconTileFill = Color.black.opacity(0.13)

    public static let glassFill = Color.white.opacity(0.09)
    public static let glassStroke = Color.white.opacity(0.14)
    public static let glassHighlight = Color.white.opacity(0.18)
}

public enum ChartColor {
    public static let dim = Color(hex: "#5E5E62")
    public static let rowName = Color(hex: "#E5E5EA")
    public static let card = Color(hex: "#121214")
    public static let track = Color(hex: "#161618")
    public static let rule = Color(hex: "#151517")
    public static let missCell = Color(hex: "#18181A")
    public static let heatLow = Color(hex: "#0E4429")
    public static let heatMid = Color(hex: "#006D32")
    public static let heatFuture = Color(hex: "#3A3A3C")
    public static let gridFaint = Color(hex: "#1C1C1C")
    public static let gridStrong = Color(hex: "#3A3A3A")
    public static let nowLine = Color(hex: "#2A2A2A")
}

public enum Drained {
    static let bezelHex = "#18181A"
    static let tickHex = "#3A3A3E"

    public static let bezel = Color(hex: bezelHex)
    public static let inner = Color(hex: "#2C2C30")
    public static let text = Color(hex: "#C7C7CC")
    static let icon = CH.textMuted
    static let iconTile = Color.white.opacity(0.08)
    static let meta = CH.textSecondary
    static let metaStrong = CH.text

    public static func overflowTicks(progress: Double, count: Int = 20) -> Int {
        guard progress > 1 else { return 0 }
        return min(count, Int(((progress - 1) * Double(count)).rounded(.down)) + 1)
    }

    static func overLabel(_ seconds: TimeInterval) -> String {
        seconds < 60 ? "just over" : "\(Fmt.words(seconds)) over"
    }
}
