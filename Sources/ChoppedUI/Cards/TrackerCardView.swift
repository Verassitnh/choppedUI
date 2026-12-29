import SwiftUI

public struct TrackerCardView: View {
    public enum Reading {
        case idle(total: TimeInterval)
        case running(elapsed: TimeInterval)
    }

    public struct Actions {
        let start: () -> Void
        let stop: () -> Void
        let cancelSchedule: () -> Void
        let takeBreak: (() -> Void)?
        let openSwitcher: (() -> Void)?

        public init(start: @escaping () -> Void, stop: @escaping () -> Void, cancelSchedule: @escaping () -> Void = {},
                    takeBreak: (() -> Void)? = nil, openSwitcher: (() -> Void)? = nil) {
            self.start = start
            self.stop = stop
            self.cancelSchedule = cancelSchedule
            self.takeBreak = takeBreak
            self.openSwitcher = openSwitcher
        }
    }

    let name: String
    let glyph: Glyph
    let color: TrackerColor
    let reading: Reading
    let detail: String
    let goalProgress: Double?
    let overBy: TimeInterval?
    let scheduledLine: String?
    let schedule: CardSchedule?
    let actions: Actions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drainStart: Date?

    public init(name: String, glyph: Glyph, color: TrackerColor, reading: Reading, detail: String,
                goalProgress: Double? = nil, overBy: TimeInterval? = nil, scheduledLine: String? = nil,
                schedule: CardSchedule? = nil, actions: Actions) {
        self.name = name
        self.glyph = glyph
        self.color = color
        self.reading = reading
        self.detail = detail
        self.goalProgress = goalProgress
        self.overBy = overBy
        self.scheduledLine = scheduledLine
        self.schedule = schedule
        self.actions = actions
    }

    private var overflow: Int { Drained.overflowTicks(progress: goalProgress ?? 0) }

    public var body: some View {
        Group {
            if overBy != nil, let drainStart {
                TimelineView(.animation) { context in
                    drainedCard(DrainFrame(elapsed: context.date.timeIntervalSince(drainStart), reduceMotion: reduceMotion))
                }
            } else if overBy != nil {
                drainedCard(.settled)
            } else {
                brightCard
            }
        }
        .onChange(of: overBy != nil) { _, isOver in drainStart = isOver ? Date() : nil }
        .task(id: drainStart) {
            guard drainStart != nil else { return }
            try? await Task.sleep(for: .seconds(DrainFrame.duration(overflow: overflow, reduceMotion: reduceMotion)))
            drainStart = nil
        }
    }

    @ViewBuilder private var brightCard: some View {
        if let goalProgress {
            TrackerBezel(color: color) {
                content(.accent)
            } footer: {
                SegmentStrip(fraction: goalProgress, accent: color.accent)
            }
        } else {
            TrackerBezel(color: color) { content(.accent) }
        }
    }

    private func drainedCard(_ frame: DrainFrame) -> some View {
        TrackerBezel(tint: Color.mix(color.tintHex, Drained.bezelHex, frame.bezel), accent: .clear) {
            ZStack {
                content(.drained)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Drained.inner)
                if frame.level < 1 { undrainedLayer(frame) }
            }
            .clipShape(TrackerCardShape.inner)
        } footer: {
            DrainStrip(frame: frame, overflow: overflow, accentHex: color.accentHex)
        }
        .scaleEffect(x: 1 + frame.squash * 0.5, y: 1 - frame.squash, anchor: .bottom)
    }

    private func undrainedLayer(_ frame: DrainFrame) -> some View {
        content(.accent)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.accent)
            .mask {
                if frame.reduceMotion {
                    Rectangle().opacity(1 - frame.level)
                } else {
                    PourShape(level: frame.level, amplitude: DrainFrame.waveHeight, phase: frame.wavePhase)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func content(_ palette: Palette) -> some View {
        Group {
            switch reading {
            case let .running(elapsed): runningRow(elapsed, palette)
            case let .idle(total): idleRow(total, palette)
            }
        }
        .transition(.cardContent)
    }

    private func runningRow(_ elapsed: TimeInterval, _ palette: Palette) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                CardTitle(name: name, glyph: glyph, text: palette.text, icon: palette.icon, iconTile: palette.iconTile)
                CardTimer(seconds: elapsed, countsDown: false, color: palette.text)
                    .accessibilityLabel("Running for \(Fmt.words(elapsed))")
                detailText(palette)
                    .geist(13, .medium, lineHeight: 17)
                    .foregroundStyle(palette.meta)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            runningControl
                .animation(CardMotion.swap, value: schedule?.date)
        }
        .padding(EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 14))
        .background { stripes }
    }

    private var runningControl: some View {
        ZStack {
            if schedule != nil {
                CardActionButton(mode: actionMode, size: 52, action: actions.cancelSchedule)
                    .transition(.blurSwap(dy: 0))
            } else if let takeBreak = actions.takeBreak, let openSwitcher = actions.openSwitcher {
                BreakSwitchControl(accent: color.accent, takeBreak: takeBreak, openSwitcher: openSwitcher)
                    .transition(.blurSwap(dy: 0))
            } else {
                StopButton(accent: color.accent, action: actions.stop)
            }
        }
    }

    private func idleRow(_ total: TimeInterval, _ palette: Palette) -> some View {
        HStack(spacing: 12) {
            IconTile(glyph: glyph, foreground: palette.icon, background: palette.iconTile)
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .geist(18, .semibold, tracking: -0.015, lineHeight: 22)
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                Group {
                    if overBy != nil {
                        detailText(palette)
                    } else if let scheduledLine {
                        Text(scheduledLine).transition(.blurSwapUp)
                    } else {
                        Text(detail).transition(.blurSwapUp)
                    }
                }
                .geist(13, .medium, lineHeight: 17)
                .foregroundStyle(palette.meta)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(CardMotion.textSwap, value: scheduledLine)
            }
            .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 40, alignment: .leading)
            ZStack(alignment: .trailing) {
                if let schedule {
                    ScheduleTime(date: schedule.date, color: palette.text)
                        .transition(.blurSwapUp)
                } else {
                    Text(Fmt.hm(total))
                        .geistMono(26, .medium, tracking: -0.05, lineHeight: 30)
                        .foregroundStyle(palette.text)
                        .lineLimit(1)
                        .fixedSize()
                        .contentTransition(.numericText())
                        .transition(.blurSwapUp)
                }
            }
            .animation(CardMotion.textSwap, value: schedule?.date)
            CardActionButton(mode: actionMode, action: schedule == nil ? actions.start : actions.cancelSchedule)
        }
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 12))
        .background { stripes }
    }

    private func detailText(_ palette: Palette) -> Text {
        guard let overBy else { return Text(detail) }
        return Text(detail) + Text(Drained.overLabel(overBy)).font(.geist(13, .semibold)).foregroundStyle(palette.strong)
    }

    private var actionMode: CardActionButton.Mode {
        guard let schedule else { return .play }
        return schedule.done ? .done : .cancel
    }

    private var stripes: some View {
        ScheduleStripes()
            .opacity(schedule == nil ? 0 : 1)
            .animation(.easeInOut(duration: 0.25), value: schedule == nil)
            .clipShape(TrackerCardShape.inner)
    }

    private struct Palette {
        let text, meta, strong, icon, iconTile: Color

        static let accent = Palette(text: CH.onAccent, meta: CH.onAccentSecondary, strong: CH.onAccent,
                                    icon: CH.onAccent, iconTile: CH.iconTileFill)
        static let drained = Palette(text: Drained.text, meta: Drained.meta, strong: Drained.metaStrong,
                                     icon: Drained.icon, iconTile: Drained.iconTile)
    }
}

struct CardTitle: View {
    let name: String
    let glyph: Glyph
    var text: Color = CH.onAccent
    var icon: Color = CH.onAccent
    var iconTile: Color = CH.iconTileFill

    var body: some View {
        HStack(spacing: 10) {
            IconTile(glyph: glyph, size: 30, radius: 9, glyphSize: 16, foreground: icon, background: iconTile)
            Text(name)
                .geist(20, .semibold, tracking: -0.015, lineHeight: 24)
                .foregroundStyle(text)
                .lineLimit(1)
        }
    }
}

struct CardTimer: View {
    let seconds: TimeInterval
    let countsDown: Bool
    let color: Color

    var body: some View {
        Text(Fmt.hms(seconds)).monospacedDigit()
            .geistPixel(62)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .contentTransition(.numericText(countsDown: countsDown))
            .animation(.snappy(duration: 0.25), value: Int(seconds))
    }
}
