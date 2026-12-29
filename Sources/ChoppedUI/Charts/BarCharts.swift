import SwiftUI

public struct PeriodBar {
    let seconds: TimeInterval
    let label: String

    public init(seconds: TimeInterval, label: String) {
        self.seconds = seconds
        self.label = label
    }
}

public struct TrendBars: View {
    let bars: [PeriodBar]

    public init(bars: [PeriodBar]) { self.bars = bars }

    public var body: some View {
        let tallest = bars.map(\.seconds).max() ?? 0
        GrowGroup { grown in
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(bars.enumerated()), id: \.offset) { i, bar in
                    let isNow = i == bars.count - 1
                    VStack(spacing: 6) {
                        if isNow {
                            Text(Fmt.hm(bar.seconds))
                                .geistMono(10, .medium, tracking: -0.01, lineHeight: 14).frame(height: 14)
                                .foregroundStyle(.white)
                                .contentTransition(.numericText())
                                .opacity(grown ? 1 : 0)
                                .animation(Motion.grow.delay(0.3), value: grown)
                        }
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(isNow ? CH.text : CH.past)
                            .frame(height: tallest > 0 ? (bar.seconds / tallest * 96).rounded() : 0)
                            .growIn(grown, delay: Double(i) * 0.03)
                        Text(isNow ? "NOW" : bar.label)
                            .geistMono(9, isNow ? .semibold : .medium, tracking: 0.02, lineHeight: 13).frame(height: 13)
                            .foregroundStyle(isNow ? Color.white : ChartColor.dim)
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

public struct GoalTrendBars: View {
    let bars: [PeriodBar]
    let goal: TimeInterval
    let accent: Color

    public init(bars: [PeriodBar], goal: TimeInterval, accent: Color) {
        self.bars = bars
        self.goal = goal
        self.accent = accent
    }

    public var body: some View {
        let scale = max(goal, bars.map(\.seconds).max() ?? 0)
        let goalLineY: CGFloat = scale > 0 ? 101 - (goal / scale * 100).rounded() : 1
        GrowGroup { grown in
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(bars.enumerated()), id: \.offset) { i, bar in
                    let isNow = i == bars.count - 1
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(isNow ? accent : CH.past)
                            .frame(height: scale > 0 ? (bar.seconds / scale * 100).rounded() : 0)
                            .growIn(grown, delay: Double(i) * 0.03)
                        Text(isNow ? "NOW" : bar.label)
                            .geistMono(8, isNow ? .semibold : .medium, lineHeight: 12).frame(height: 12)
                            .foregroundStyle(isNow ? Color.white : ChartColor.dim)
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 119, alignment: .bottom)
            .overlay(alignment: .top) {
                if goal > 0 {
                    HorizontalLine()
                        .stroke(Color.white.opacity(0x47 / 255), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .frame(height: 1)
                        .offset(y: goalLineY - 1)
                }
            }
            .overlay(alignment: .topTrailing) {
                if goal > 0 {
                    Text("GOAL \(Fmt.words(goal).uppercased())")
                        .geistMono(8, .medium, tracking: 0.06, lineHeight: 12).frame(height: 12)
                        .foregroundStyle(CH.textTertiary)
                        .offset(y: goalLineY - 17)
                }
            }
        }
    }
}

private struct HorizontalLine: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.minX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

public struct DayBar {
    let seconds: TimeInterval
    let label: String
    let isToday: Bool
    let accessibilityName: String

    var isEmpty: Bool { seconds < 60 }

    public init(seconds: TimeInterval, label: String, isToday: Bool, accessibilityName: String) {
        self.seconds = seconds
        self.label = label
        self.isToday = isToday
        self.accessibilityName = accessibilityName
    }
}

public struct WeekStrip: View {
    let days: [DayBar]
    let accent: Color

    public init(days: [DayBar], accent: Color) {
        self.days = days
        self.accent = accent
    }

    public var body: some View {
        let longest = max(days.map(\.seconds).max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                let isLit = day.isToday && !day.isEmpty
                VStack(spacing: 8) {
                    Text(day.isEmpty ? "–" : Fmt.hm(day.seconds))
                        .geistMono(11, isLit ? .semibold : .medium, tracking: -0.02, lineHeight: 15)
                        .foregroundStyle(isLit ? Color.white : CH.textTertiary)
                        .contentTransition(.numericText())
                    if day.isEmpty {
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(accent.opacity(0.18))
                            .frame(height: 4)
                    } else {
                        GrowBar(height: max(4, (48 * day.seconds / longest).rounded()),
                                color: day.isToday ? accent : accent.opacity(0.45))
                    }
                    Text(day.label)
                        .geistMono(12, day.isToday ? .bold : .medium, lineHeight: 16)
                        .foregroundStyle(day.isToday ? Color.white : CH.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.accessibilityName): \(Fmt.words(day.seconds))")
            }
        }
    }
}

public struct DayBars: View {
    let days: [DayBar]
    let accent: Color

    public init(days: [DayBar], accent: Color) {
        self.days = days
        self.accent = accent
    }

    public var body: some View {
        let longest = days.map(\.seconds).max() ?? 0
        GrowGroup { grown in
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(days.enumerated()), id: \.offset) { i, day in
                    VStack(spacing: 6) {
                        Text(day.isEmpty ? "–" : Fmt.hm(day.seconds))
                            .geistMono(9, .medium, lineHeight: 13).frame(height: 13)
                            .foregroundStyle(day.isToday && !day.isEmpty ? Color.white : ChartColor.dim)
                            .fixedSize()
                        Group {
                            if day.isEmpty {
                                RoundedRectangle(cornerRadius: 2, style: .continuous).fill(CH.raised).frame(height: 3)
                            } else {
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(day.isToday ? accent : CH.past)
                                    .frame(height: longest > 0 ? (day.seconds / longest * 64).rounded() : 0)
                            }
                        }
                        .growIn(grown, delay: Double(i) * 0.04)
                        Text(day.label)
                            .geistMono(10, .medium, lineHeight: 14).frame(height: 14)
                            .foregroundStyle(day.isToday ? Color.white : CH.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}
