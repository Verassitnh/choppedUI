import SwiftUI
import Testing
@testable import ChoppedUI

@MainActor
@Suite struct PlannedStripTests {
    @Test func plannedTicksFollowTheFilledOnes() {
        let strip = SegmentStrip(fraction: 0.45, accent: .green, planned: 0.4)
        #expect(strip.filled == 9)
        #expect(strip.filledOrPlanned == 17)
    }

    @Test func aStripWithNoPlanLooksAsItAlwaysHas() {
        let strip = SegmentStrip(fraction: 0.45, accent: .green)
        #expect(strip.filledOrPlanned == strip.filled)
    }

    @Test func aPlanPastTheTargetStopsAtTheEnd() {
        #expect(SegmentStrip(fraction: 0.9, accent: .green, planned: 0.5).filledOrPlanned == 20)
    }
}

@MainActor
@Suite struct TargetChartTests {
    @Test func theTallestThingFillsTheChart() {
        #expect(TargetBars.heights(of: [1600, 3200], target: 3200, height: 100) == [50, 100])
        #expect(TargetBars.heights(of: [4000, 2000], target: 3200, height: 100) == [100, 50])
        #expect(TargetBars.heights(of: [0, 0], target: 0, height: 100) == [0, 0])
    }

    @Test func anEmptyBarSaysSo() {
        #expect(TargetBar(id: "1", label: "M", value: 0, valueText: "0", isSelected: false, spokenName: "Monday").spokenLabel == "Monday, nothing yet")
        #expect(TargetBar(id: "1", label: "M", value: 3180, valueText: "3,180", isSelected: false).spokenLabel == "M, 3,180")
    }

    @Test func gridLinesLandOnRoundValuesInsideTheRange() {
        #expect(TargetLineChart.gridValues(in: 171.5...175) == [172, 174])
        #expect(TargetLineChart.gridValues(in: 77.8...79.3) == [78, 78.5, 79])
    }
}

@MainActor
@Suite struct ValueWheelTests {
    @Test func snapsToStepsAndStaysInRange() {
        #expect(ValueWheel.detent(near: 172.13, step: 0.2, range: 80...400) == 172.2)
        #expect(ValueWheel.detent(near: 20, step: 0.2, range: 80...400) == 80)
        #expect(ValueWheel.detent(near: 999, step: 0.2, range: 80...400) == 400)
    }
}
