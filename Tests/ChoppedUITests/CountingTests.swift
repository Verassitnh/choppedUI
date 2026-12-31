import SwiftUI
import Testing
import UIKit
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

@MainActor
@Suite struct TabBarTests {
    private let glyphs: [TabGlyph] = [.bowl, .bubble, .target, .checkCircle, .bars, .calendar, .bag]

    @Test func selectedIconsAreFilledIn() throws {
        for glyph in glyphs {
            let outlined = inkCoverage(glyph.uiImage(isSelected: false)), filled = inkCoverage(glyph.uiImage(isSelected: true))
            #expect(outlined > 0.03)
            #expect(filled > outlined * 1.3)
        }
    }

    @Test func iconsAreFoundByPositionEvenWhenTheSelectedOneIsDrawnTwice() {
        #expect(TabVisit.columns([200, 40, 120, 121, 340], isRightToLeft: false) == [40, 120, 200, 340])
        #expect(TabVisit.columns([200, 40, 120], isRightToLeft: true) == [200, 120, 40])
    }

    @Test(arguments: [TabGlyph.VisitMotion.drop, .swing, .pop, .grow])
    func motionsAreShortAndPlayOnce(motion: TabGlyph.VisitMotion) {
        let animation = TabVisit.animation(motion)
        #expect(animation.duration <= 0.5)
        #expect(animation.repeatCount == 0)
    }

    @Test func aCompletedTabStartsAsItsIconAndEndsAsACheck() {
        let before = TabCompletion(progress: 0.01, color: .blue), after = TabCompletion(progress: 1, color: .blue)
        #expect(before.glyphOpacity == 1 && before.checkShown == 0)
        #expect(after.glyphOpacity == 0 && after.checkShown == 1 && after.discScale == 1)
    }

    private func inkCoverage(_ image: UIImage) -> Double {
        let side = 78
        var alpha = [UInt8](repeating: 0, count: side * side)
        alpha.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)
            if let cgImage = image.cgImage { context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: side, height: side)) }
        }
        return Double(alpha.reduce(0) { $0 + Int($1) }) / Double(255 * side * side)
    }
}
