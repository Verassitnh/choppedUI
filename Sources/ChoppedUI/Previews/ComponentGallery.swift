#if DEBUG
import SwiftUI

struct ComponentGallery: View {
    enum Page: String, CaseIterable {
        case cards, controls, charts, counting, tabBar, texture, conversation
    }

    let page: Page
    @State private var glyph = Glyph.music
    @State private var color = TrackerColor.pink
    @State private var period = "WEEK"
    @State private var range = "W"
    @State private var minutes = 12
    @State private var showsName = true
    @State private var weight = 172.0

    private static let now = Date(timeIntervalSince1970: 1_793_000_000)
    private static let hour: TimeInterval = 3600
    private static let chartWidth: CGFloat = 353

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            switch page {
            case .cards: cards
            case .controls: controls
            case .charts: charts
            case .counting: counting
            case .tabBar: tabBar
            case .texture: texture
            case .conversation: conversation
            }
        }
        .padding(20)
        .frame(width: 393, alignment: .leading)
        .background(CH.bg)
        .preferredColorScheme(.dark)
    }

    private var conversation: some View {
        VStack(alignment: .leading, spacing: 18) {
            ChatBubble("I ate four glazed donuts")
            BlurInText("Four of them is **760 calories**. That leaves 1,340 for today:\n- chicken and rice for dinner\n- a shake before bed", animates: false)
            HStack(spacing: 24) {
                LoopLoader(size: 20)
                LoopLoader(size: 32, color: TrackerColor.blue.accent)
                LoopLoader(size: 48, color: TrackerColor.orange.accent)
            }
            Waveform(levels: [0.1, 0.4, 0.9, 0.5, 0.7, 0.3, 0.6, 0.2, 0.1], accent: TrackerColor.blue.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var texture: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(["Indigo", "Red"], id: \.self) { name in
                HeroNumber("3,194", unit: "kcal", color: .black, unitColor: .black).padding(20).frame(maxWidth: .infinity, alignment: .leading)
                    .background { TexturedSurface(name == "Red" ? .red : .indigo).clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous)) }
            }
            HStack(spacing: 8) {
                MeterCard(label: "Protein", value: "114", unit: "g", caption: "left of 180", color: .purple, fraction: 0.4)
                MeterCard(label: "Carbs", value: "220", unit: "g", caption: "left of 400", color: .orange, fraction: 0.5)
            }
        }
        .environment(\.surfaceGrain, 0.16)
        .environment(\.hasReadableSecondaryText, true)
    }

    private static let tabs: [(name: String, glyph: TabGlyph)] = [("Meals", .bowl), ("Chat", .bubble), ("Today", .checkCircle), ("Progress", .bars), ("Plan", .calendar), ("Shop", .bag)]

    private var tabBar: some View {
        VStack(alignment: .leading, spacing: 18) {
            tabIcons("Outlined", isSelected: false)
            tabIcons("Selected, filled", isSelected: true)
        }
    }

    private func tabIcons(_ title: String, isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabelText(title)
            HStack(spacing: 0) {
                ForEach(Self.tabs, id: \.name) { tab in
                    VStack(spacing: 3) {
                        tab.glyph.image(isSelected: isSelected)
                        Text(tab.name).geist(11, .semibold, lineHeight: 14)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 10)
            .background(CH.raised, in: Capsule())
        }
    }

    private var actions: TrackerCardView.Actions {
        .init(start: {}, stop: {}, takeBreak: {}, openSwitcher: {})
    }

    @ViewBuilder private var cards: some View {
        TrackerCardView(name: "Deep Work", glyph: .target, color: .blue, reading: .running(elapsed: 3001),
                        detail: "Clocked in · 20:06 · 22:49 of 25h", goalProgress: 0.91, actions: actions)
        TrackerCardView(name: "Meetings", glyph: .people, color: .orange, reading: .idle(total: 5.4 * Self.hour),
                        detail: "Weekly · 8h goal", goalProgress: 0.67, actions: actions)
        TrackerCardView(name: "Exercise", glyph: .pulse, color: .teal, reading: .idle(total: 0.5 * Self.hour),
                        detail: "Daily · 45m · 6-day streak", goalProgress: 0.67, scheduledLine: "Takes over soon",
                        schedule: CardSchedule(date: Self.now), actions: actions)
        TrackerCardView(name: "Email", glyph: .mail, color: .purple, reading: .idle(total: 0.6 * Self.hour),
                        detail: "Daily · 30m · ", goalProgress: 1.2, overBy: 360, actions: actions)
        BreakCardView(trackerName: "Deep Work", start: Self.now.addingTimeInterval(-180),
                      end: Self.now.addingTimeInterval(120), now: Self.now, openSwitcher: {})
    }

    @ViewBuilder private var counting: some View {
        HoldTitle("Hulk", hidden: "eat big, get big", isRevealed: false)
        HeroNumber("1,838", unit: "kcal")
        SegmentStrip(fraction: 0.45, accent: TrackerColor.grass.accent, height: 14, planned: 0.4)
        HStack(spacing: 8) {
            MeterCard(label: "Protein", value: "114", unit: "g", caption: "left of 180", color: .purple, fraction: 0.37)
            MeterCard(label: "Carbs", value: "220", unit: "g", caption: "left of 400", color: .orange, fraction: 0.45)
            MeterCard(label: "Fat", value: "56", unit: "g", caption: "left of 98", color: .pink, fraction: 0.43)
        }
        CheckCard(title: "Chicken burrito bowl", glyph: .bowl, color: .grass, value: "774", detail: "Lunch · 48 g protein", checkLabel: "Mark as eaten") {}
        ActionCard(title: "Make the grocery list", detail: "7 recipes, 35 servings", glyph: .basket, color: .grass) {}
        CheckRow(title: "Mass shake", note: "Snack", value: "690", isOn: true, accent: TrackerColor.grass.accent) {}
        CheckRow(title: "Chicken burrito bowl", note: "Lunch", value: "774", isOn: false, accent: TrackerColor.grass.accent) {}
        CheckRow(title: "Potatoes", value: "2.6 lb", isOn: false, shape: .square, accent: TrackerColor.grass.accent) {}
        StackBar(parts: [.init(name: "Protein", share: 0.22, color: TrackerColor.purple.accent), .init(name: "Carbs", share: 0.5, color: TrackerColor.orange.accent),
                         .init(name: "Fat", share: 0.28, color: TrackerColor.pink.accent)], height: 10)
        ValueWheel(value: $weight, step: 0.2, stepsPerLabel: 5, range: 80...400, label: "Weight") { String(format: "%.0f", $0) }
        TargetBars(bars: ["M", "T", "W", "T", "F"].enumerated().map { index, day in
            TargetBar(id: "\(index)", label: day, value: index < 3 ? [3180, 2960, 3240][index] : 0, valueText: "\([3180, 2960, 3240, 0, 0][index])", isSelected: index == 2)
        }, target: 3200, accent: TrackerColor.grass.accent)
        TargetLineChart(readings: [172, 172.6, 171.8, 172.9, 173.2, 173.6].enumerated().map { .init(at: Double($0) / 5, value: $1) },
                        trend: [172, 172.2, 172.4, 172.9, 173.3, 173.8].enumerated().map { .init(at: Double($0) / 5, value: $1) },
                        target: [.init(at: 0, value: 172), .init(at: 1, value: 174.8)], accent: TrackerColor.grass.accent,
                        startLabel: "Jan 4", endLabel: "Today") { String(format: "%.0f", $0) }
        ChatBubble("Had a banana and a handful of almonds after class")
        Waveform(levels: [0.1, 0.4, 0.9, 0.6, 1, 0.3, 0.7, 0.1], accent: TrackerColor.grass.accent)
    }

    @ViewBuilder private var controls: some View {
        HStack(spacing: 12) {
            PlayButton {}
            StopButton(accent: color.accent) {}
            SwapButton(foreground: color.accent) {}
            GlassCircleButton {}
            GlassStopButton {}
            CircleIconButton(glyph: .close) {}
        }
        GlyphPicker(selection: $glyph, accent: color.accent)
        ColorSwatchPicker(selection: $color)
        SegmentedPicker(["DAY", "WEEK", "MONTH", "YEAR"], selection: period, style: .filled, title: { $0 }) { period = $0 }
        SegmentedPicker(["W", "M", "6M", "Y"], selection: range, style: .quiet, title: { $0 }) { range = $0 }
        ReadoutStepper(value: "0:30", decrease: StepperAction("Decrease", isEnabled: true) {},
                       increase: StepperAction("Increase", isEnabled: true) {})
        MinuteWheel(base: Self.now, now: Self.now, range: -30...30, label: "Switch time", offset: $minutes)
        FormGroup {
            FormToggleRow("Show tracker name", isOn: $showsName)
            FormRow("Default break") {
                InlineStepper(value: "5m", decrease: StepperAction("Shorter", isEnabled: false) {},
                              increase: StepperAction("Longer", isEnabled: true) {})
            }
            FormButtonRow("Delete account", color: CH.destructive) {}
        }
        HStack(spacing: 20) {
            BlockButton("Break", glyph: .cup, kind: .secondary) {}
            BlockButton("Switch", glyph: .swap, kind: .primary(glyphColor: color.accent)) {}
        }
        .padding(12)
        .background(color.accent, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
        PrimaryButton("Copy key") {}
        HStack {
            GlassPill(glyph: .plus, title: "Add") {}
            ChevronPill("Open tracker") {}
            CapsButton("DELETE", color: CH.alert) {}
        }
    }

    private static let comparison = [
        ComparisonItem(id: 1, name: "Deep Work", color: TrackerColor.blue.accent, current: 22.8 * hour, previous: 19.5 * hour),
        ComparisonItem(id: 2, name: "Meetings", color: TrackerColor.orange.accent, current: 5.4 * hour, previous: 6.2 * hour),
        ComparisonItem(id: 3, name: "Exercise", color: TrackerColor.teal.accent, current: 3.1 * hour, previous: 2.6 * hour),
    ]

    private static let bars = [28, 24, 31, 26, 30, 33, 28, 31.3].enumerated().map { i, hours in
        PeriodBar(seconds: hours * hour, label: "SEP \(i + 1)")
    }

    private static let days = zip(["S", "M", "T", "W", "T", "F", "S"], [0, 5.2, 4.1, 6, 4.4, 3.1, 0]).enumerated().map { i, day in
        DayBar(seconds: day.1 * hour, label: day.0, isToday: i == 5, accessibilityName: day.0)
    }

    private static let outcomes: [PeriodOutcome] = [.hit, .hit, .missed, .hit, .hit, .hit, .missed, .hit, .hit, .hit, .hit, .inProgress]

    @ViewBuilder private var charts: some View {
        HeroTotal(label: "This week", total: Self.comparison.currentTotal, previous: Self.comparison.previousTotal,
                  comparedTo: "vs last week")
            .frame(maxWidth: .infinity)
        ComparisonBars(items: Self.comparison, currentLabel: "THIS WEEK", previousLabel: "LAST WEEK", width: Self.chartWidth)
        ComparisonTable(items: Self.comparison)
        SectionLabel("8-week trend", value: "avg 28:55")
        TrendBars(bars: Self.bars)
        WeekStrip(days: Self.days, accent: TrackerColor.blue.accent)
        HStack(spacing: 12) {
            GoalCardView(name: "Deep Work", accent: TrackerColor.blue.accent, progress: 0.91, streak: "4w",
                         caption: "WEEK 22:49 / 25:00", outcomes: Self.outcomes)
            GoalCardView(name: "Exercise", accent: TrackerColor.teal.accent, progress: 0.67, streak: "6d",
                         caption: "TODAY 0:30 / 0:45", outcomes: Self.outcomes)
        }
        GoalLineChart(lines: [
            GoalLine(id: 1, name: "Deep Work", color: TrackerColor.blue.accent, values: [0.6, 0.7, 0.65, 0.8, 0.75, 0.9, 0.85, 1]),
            GoalLine(id: 2, name: "Meetings", color: TrackerColor.orange.accent, values: [0.9, 0.7, 0.8, 0.6, 0.7, 0.55, 0.6, 0.7]),
        ], highlightedID: 1, weekLabels: (1...8).map { "SEP \($0)" }, width: Self.chartWidth)
        Heatmap(levels: (0..<82).map { Heatmap.Level(rawValue: ($0 * 7 + $0 / 5) % 4) ?? .none },
                monthLabels: [.init(column: 0, text: "AUG"), .init(column: 5, text: "SEP"), .init(column: 9, text: "OCT")],
                width: Self.chartWidth)
        StreakLanes(lanes: [
            StreakLane(id: 1, name: "Exercise", accent: TrackerColor.teal.accent, runs: [2...20, 30...41, 60...82], slotCount: 84, longest: "23d"),
            StreakLane(id: 2, name: "Deep Work", accent: TrackerColor.blue.accent, runs: [1...3, 7...11], slotCount: 12, longest: "5w"),
        ], startLabel: "AUG", width: Self.chartWidth)
    }
}

#Preview("Cards") { ScrollView { ComponentGallery(page: .cards) }.background(CH.bg) }
#Preview("Controls") { ScrollView { ComponentGallery(page: .controls) }.background(CH.bg) }
#Preview("Charts") { ScrollView { ComponentGallery(page: .charts) }.background(CH.bg) }
#Preview("Texture") { ComponentGallery(page: .texture) }
#Preview("Tab bar") { ComponentGallery(page: .tabBar) }
#endif
