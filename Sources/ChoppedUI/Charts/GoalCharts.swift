import SwiftUI

public enum PeriodOutcome: Equatable, Sendable {
    case hit, missed, inProgress
}

public struct GoalCardView: View {
    let name: String
    let accent: Color
    let progress: Double
    let streak: String
    let caption: String
    let outcomes: [PeriodOutcome]

    public init(name: String, accent: Color, progress: Double, streak: String, caption: String, outcomes: [PeriodOutcome]) {
        self.name = name
        self.accent = accent
        self.progress = progress
        self.streak = streak
        self.caption = caption
        self.outcomes = outcomes
    }

    private var faint: Color { accent.opacity(0x2E / 255) }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                HStack(spacing: 8) {
                    DotView(color: accent, size: 7)
                    Text(name).geist(13, .semibold, lineHeight: 17).frame(height: 17).foregroundStyle(CH.textMuted).lineLimit(1)
                }
                Spacer(minLength: 0)
                SmallChevron()
            }
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(Fmt.percent(progress))
                    .geistMono(24, .medium, tracking: -0.04, lineHeight: 28).frame(height: 28)
                    .foregroundStyle(CH.text)
                    .contentTransition(.numericText())
                Spacer(minLength: 0)
                Text(streak)
                    .geistMono(11, .medium, lineHeight: 15).frame(height: 15)
                    .foregroundStyle(accent)
            }
            ProgressCapsule(fraction: progress, fill: accent, track: faint, height: 4)
            Text(caption)
                .geistMono(9, .medium, tracking: 0.04, lineHeight: 13).frame(height: 13)
                .foregroundStyle(CH.textTertiary)
                .lineLimit(1)
            HStack(spacing: 4) {
                ForEach(Array(outcomes.enumerated()), id: \.offset) { _, outcome in dot(outcome) }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ChartColor.card, in: shape)
        .contentShape(shape)
    }

    @ViewBuilder private func dot(_ outcome: PeriodOutcome) -> some View {
        switch outcome {
        case .inProgress:
            Circle()
                .strokeBorder(accent, style: StrokeStyle(lineWidth: 1.5, dash: [2.0, 1.53]))
                .frame(width: 6, height: 6)
        case .hit: DotView(color: accent)
        case .missed: DotView(color: faint)
        }
    }
}

public struct OutcomeRow: View {
    let outcomes: [PeriodOutcome]

    public init(outcomes: [PeriodOutcome]) { self.outcomes = outcomes }

    public var body: some View {
        GrowGroup { grown in
            HStack(spacing: 4) {
                ForEach(Array(outcomes.enumerated()), id: \.offset) { i, outcome in
                    cell(outcome)
                        .frame(maxWidth: .infinity)
                        .frame(height: 18)
                        .opacity(grown ? 1 : 0)
                        .animation(Motion.grow.delay(Double(i) * 0.025), value: grown)
                }
            }
        }
    }

    @ViewBuilder private func cell(_ outcome: PeriodOutcome) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3, style: .continuous)
        switch outcome {
        case .inProgress: shape.strokeBorder(ChartColor.dim, style: StrokeStyle(lineWidth: 1.5, dash: [4, 2.5]))
        case .hit: shape.fill(CH.pastLight)
        case .missed: shape.fill(ChartColor.missCell)
        }
    }
}

public struct StreakBar: View {
    let runs: [ClosedRange<Int>]
    let currentRun: ClosedRange<Int>?
    let periodCount: Int
    let accent: Color
    let width: CGFloat

    public init(runs: [ClosedRange<Int>], currentRun: ClosedRange<Int>?, periodCount: Int, accent: Color, width: CGFloat) {
        self.runs = runs
        self.currentRun = currentRun
        self.periodCount = periodCount
        self.accent = accent
        self.width = width
    }

    public var body: some View {
        let periodWidth = width / CGFloat(max(1, periodCount))
        GrowGroup { grown in
            ZStack(alignment: .topLeading) {
                Capsule().fill(ChartColor.track).frame(width: width, height: 10)
                ForEach(Array(runs.enumerated()), id: \.offset) { i, run in
                    Capsule()
                        .fill(run == currentRun ? accent : CH.pastMid)
                        .frame(width: max(4, (CGFloat(run.count) * periodWidth - 4).rounded()), height: 10)
                        .growIn(grown, axis: .horizontal, delay: Double(i) * 0.06)
                        .offset(x: CGFloat(run.lowerBound) * periodWidth)
                }
            }
            .frame(width: width, height: 10, alignment: .topLeading)
        }
    }
}

public struct StreakLane: Identifiable {
    public let id: Int64
    let name: String
    let accent: Color
    let runs: [ClosedRange<Int>]
    let slotCount: Int
    let longest: String

    public init(id: Int64, name: String, accent: Color, runs: [ClosedRange<Int>], slotCount: Int, longest: String) {
        self.id = id
        self.name = name
        self.accent = accent
        self.runs = runs
        self.slotCount = slotCount
        self.longest = longest
    }

    var latestLongestRun: Int? {
        runs.enumerated().max { a, b in
            a.element.count != b.element.count ? a.element.count < b.element.count : a.offset < b.offset
        }?.offset
    }
}

public struct StreakLanes: View {
    let lanes: [StreakLane]
    let startLabel: String
    let width: CGFloat

    private static let trackX: CGFloat = 78
    private static let arrowSidePadding: CGFloat = 1.67

    public init(lanes: [StreakLane], startLabel: String, width: CGFloat) {
        self.lanes = lanes
        self.startLabel = startLabel
        self.width = width
    }

    private var trackWidth: CGFloat { max(0, width - 112) }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            title
            GrowGroup { grown in
                VStack(spacing: 0) {
                    ForEach(Array(lanes.enumerated()), id: \.element.id) { index, lane in
                        row(lane, grown: grown, delay: Double(index) * 0.05)
                    }
                }
            }
        }
    }

    private var title: some View {
        HStack(spacing: 0) {
            SectionLabelText("Streaks · \(startLabel)").padding(.trailing, 7.48)
            SectionLabelText("→").padding(.horizontal, Self.arrowSidePadding)
            SectionLabelText("now").padding(.leading, 7.48)
            Spacer(minLength: 12)
            SectionValueText("longest")
        }
        .frame(height: 16)
        .accessibilityElement(children: .combine)
    }

    private func row(_ lane: StreakLane, grown: Bool, delay: Double) -> some View {
        let slotWidth = trackWidth / CGFloat(lane.slotCount)
        let highlighted = lane.latestLongestRun
        return ZStack(alignment: .topLeading) {
            Text(lane.name.uppercased())
                .font(.geistMono(9, .regular)).tracking(0.5)
                .foregroundStyle(CH.textTertiary)
                .lineLimit(1)
                .frame(width: Self.trackX - 4, alignment: .leading)
                .svgPlaced(x: 0, baseline: 17.5)
            Capsule().fill(ChartColor.track)
                .frame(width: trackWidth, height: 8)
                .offset(x: Self.trackX, y: 10)
            ForEach(Array(lane.runs.enumerated()), id: \.offset) { i, run in
                let w = max(3, CGFloat(run.count) * slotWidth - 1.2)
                RoundedRectangle(cornerRadius: min(4, w / 2), style: .continuous)
                    .fill(i == highlighted ? lane.accent : lane.accent.opacity(0.45))
                    .frame(width: w, height: 8)
                    .growIn(grown, axis: .horizontal, delay: delay)
                    .offset(x: Self.trackX + CGFloat(run.lowerBound) * slotWidth, y: 10)
            }
            Text(lane.longest)
                .font(.geistMono(11, .regular))
                .foregroundStyle(CH.textMuted)
                .svgPlaced(x: width, baseline: 17.5, anchor: .end)
        }
        .frame(width: width, height: 28, alignment: .topLeading)
    }
}
