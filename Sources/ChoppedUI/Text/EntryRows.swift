import SwiftUI

public struct EntryDayHeader: View {
    let title: String
    let total: TimeInterval
    let breakTotal: TimeInterval

    public init(title: String, total: TimeInterval, breakTotal: TimeInterval) {
        self.title = title
        self.total = total
        self.breakTotal = breakTotal
    }

    public var body: some View {
        HStack(spacing: 10) {
            Text(title)
            Spacer()
            if breakTotal >= 60 {
                HStack(spacing: 4) {
                    GlyphView(.cup, size: 12, color: CH.textTertiary)
                    Text(Fmt.hm(breakTotal)).contentTransition(.numericText())
                }
                .foregroundStyle(CH.textTertiary)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(Fmt.words(breakTotal)) on break")
            }
            Text(Fmt.hm(total)).contentTransition(.numericText())
        }
        .geist(13, .medium, lineHeight: 16)
        .foregroundStyle(CH.textSecondary)
    }
}

public struct EntryRow: View {
    let start: Date
    let end: Date?
    let duration: TimeInterval
    let isBreak: Bool
    let accent: Color

    public init(start: Date, end: Date?, duration: TimeInterval, isBreak: Bool, accent: Color) {
        self.start = start
        self.end = end
        self.duration = duration
        self.isBreak = isBreak
        self.accent = accent
    }

    private var isRunning: Bool { end == nil }
    private static let bright = Color(hex: "#C8C8C8")
    private static let faint = Color(hex: "#5E5E5E")

    public var body: some View {
        HStack {
            HStack(spacing: 0) {
                Text("\(Fmt.time(start)) → ")
                Text(end.map { Fmt.time($0) } ?? "now")
            }
            .geistMono(17, .regular, tracking: -0.03, lineHeight: 22)
            .foregroundStyle(isBreak ? CH.textTertiary : Self.bright)
            if isBreak {
                BreakTag().padding(.leading, 8)
            }
            Spacer()
            HStack(spacing: 8) {
                if isRunning {
                    DotView(color: isBreak ? TrackerColor.breakGreen.accent : accent, size: 7)
                }
                Text(Fmt.hm(duration))
                    .geistMono(17, .medium, tracking: -0.03, lineHeight: 22)
                    .foregroundStyle(isRunning && !isBreak ? Self.bright : Self.faint)
                    .contentTransition(.numericText())
            }
        }
        .frame(height: 52)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

private struct BreakTag: View {
    var body: some View {
        let green = TrackerColor.breakGreen.accent
        HStack(spacing: 5) {
            GlyphView(.cup, size: 12, color: green)
            Text("Break").geist(12, .semibold, lineHeight: 16)
        }
        .foregroundStyle(green)
        .padding(.horizontal, 8)
        .frame(height: 22)
        .background(green.opacity(0.14), in: Capsule())
    }
}
