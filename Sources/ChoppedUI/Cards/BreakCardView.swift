import SwiftUI

public struct BreakCardView: View {
    let trackerName: String
    let start: Date
    let end: Date
    let now: Date
    let openSwitcher: () -> Void

    public init(trackerName: String, start: Date, end: Date, now: Date, openSwitcher: @escaping () -> Void) {
        self.trackerName = trackerName
        self.start = start
        self.end = end
        self.now = now
        self.openSwitcher = openSwitcher
    }

    private var isOver: Bool { now >= end }
    private var overBy: TimeInterval { now.timeIntervalSince(end) }
    private var elapsed: TimeInterval { now.timeIntervalSince(start) }
    private var shown: TimeInterval { isOver ? elapsed : -overBy }
    private var progress: Double { isOver ? 1 : elapsed / max(1, end.timeIntervalSince(start)) }

    public var body: some View {
        let green = TrackerColor.breakGreen
        TrackerBezel(color: green) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    CardTitle(name: "Break", glyph: .cup)
                    CardTimer(seconds: shown, countsDown: !isOver, color: CH.onAccent)
                        .accessibilityLabel(isOver ? "On break for \(Fmt.words(shown)), \(Fmt.words(overBy)) over"
                                                   : "\(Fmt.words(shown)) of break left")
                    detail
                        .geist(13, .medium, lineHeight: 17)
                        .foregroundStyle(CH.onAccentSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SwapButton(foreground: green.accent, action: openSwitcher)
            }
            .padding(EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 14))
        } footer: {
            SegmentStrip(fraction: progress, accent: green.accent)
        }
    }

    private var detail: Text {
        guard isOver else { return Text("From \(trackerName) · ends \(Fmt.time(end))") }
        return Text("From \(trackerName) · ")
            + Text("+\(Fmt.timer(overBy)) over").font(.geist(13, .semibold)).foregroundStyle(CH.onAccent)
    }
}
