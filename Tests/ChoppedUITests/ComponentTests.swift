import SwiftUI
import Testing
@testable import ChoppedUI

@Suite struct SegmentStripTests {
    @Test(arguments: [(-0.5, 0), (0, 0), (0.5, 10), (0.913, 18), (1, 20), (3, 20)])
    func fillsTheNearestWholeSegment(fraction: Double, filled: Int) {
        #expect(SegmentStrip(fraction: fraction, accent: .blue).filled == filled)
    }
}

@Suite struct DrainTests {
    @Test(arguments: [(0.9, 0), (1, 0), (1.01, 1), (1.12, 3), (5, 20)])
    func lightsOneTickPerFivePercentOver(progress: Double, ticks: Int) {
        #expect(Drained.overflowTicks(progress: progress) == ticks)
    }

    @Test func startsBrightAndSettlesDrained() {
        #expect(DrainFrame(elapsed: 0, reduceMotion: false).level == 0)
        #expect(DrainFrame(elapsed: 10, reduceMotion: false).level == 1)
        #expect(DrainFrame.settled.level == 1)
        #expect(DrainFrame.settled.squash == 0)
    }

    @Test func reduceMotionShortensTheDrain() {
        #expect(DrainFrame.duration(overflow: 5, reduceMotion: true) < DrainFrame.duration(overflow: 5, reduceMotion: false))
    }
}

@Suite struct ChartTests {
    @Test func splitBarShrinksOnlyWhenGapsOverflow() {
        let full = SplitBar.widths([1, 1], scale: 2, width: 100)
        #expect(full == [49, 49])
        let half = SplitBar.widths([1, 1], scale: 4, width: 100)
        #expect(half == [25, 25])
        #expect(SplitBar.widths([], scale: 0, width: 100).isEmpty)
    }

    @Test func goalLineStaysInsideThePlot() {
        #expect(GoalLineChart.y(1) == 30)
        #expect(GoalLineChart.y(0.5) == 130)
        #expect(GoalLineChart.y(9) == 6)
        #expect(GoalLineChart.y(-9) == 154)
    }

    @Test func streakLaneHighlightsTheLatestOfEquallyLongRuns() {
        let lane = StreakLane(id: 1, name: "Exercise", accent: .green, runs: [0...2, 5...5, 8...10], slotCount: 12, longest: "3w")
        #expect(lane.latestLongestRun == 2)
    }

    @Test func comparisonTotalsAddUp() {
        let items = [ComparisonItem(id: 1, name: "A", color: .red, current: 10, previous: 4),
                     ComparisonItem(id: 2, name: "B", color: .blue, current: 5, previous: 6)]
        #expect(items.currentTotal == 15)
        #expect(items.previousTotal == 10)
    }
}
