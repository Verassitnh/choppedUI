import SwiftUI
import Testing
import UIKit
@testable import ChoppedUI

@Suite struct ColorTests {
    @Test func parsesSixDigitHexWithOrWithoutHash() {
        #expect(HexColor("#4A8BE5") == HexColor("4A8BE5"))
        #expect(HexColor("#FF0000").red == 1)
        #expect(HexColor("#FF0000").opacity == 1)
    }

    @Test func readsAlphaFromTheLastTwoOfEightDigits() {
        let color = HexColor("#0000FF80")
        #expect(color.blue == 1)
        #expect(color.red == 0)
        #expect(abs(color.opacity - 128.0 / 255) < 0.0001)
    }

    @Test func derivesTintsThatMatchTheShippedPalette() {
        #expect(TrackerColor.green.tintHex == "#213025")
        #expect(TrackerColor.yellow.tintHex == "#36301B")
        #expect(TrackerColor.breakGreen.tintHex == "#29351B")
    }

    @Test func looksUpPaletteColorsByHexInAnyCase() {
        #expect(TrackerColor.forHex("4a8be5") == .blue)
        #expect(TrackerColor.forHex("#123456").accentHex == "#123456")
    }
}

@Suite struct TypographyTests {
    @Test func everyBundledFontLoads() {
        #expect(GeistFont.missing.isEmpty)
    }
}

@Suite struct FmtTests {
    @Test func formatsDurations() {
        #expect(Fmt.hm(5 * 3600 + 24 * 60 + 59) == "5:24")
        #expect(Fmt.hms(3001) == "00:50:01")
        #expect(Fmt.timer(3001) == "50:01")
        #expect(Fmt.timer(3646) == "1:00:46")
        #expect(Fmt.words(2 * 3600 + 11 * 60) == "2h 11m")
        #expect(Fmt.goal(minutes: 1500) == "25h")
        #expect(Fmt.hm(-60) == "0:00")
    }

    @Test func formatsChanges() {
        #expect(Fmt.delta(-46 * 60) == "\u{2212}0:46")
        #expect(Fmt.delta(0) == "+0:00")
        #expect(Fmt.signedPercent(80, vs: 100) == "\u{2212}20%")
        #expect(Fmt.signedPercent(1, vs: 0) == nil)
    }

    @Test(arguments: [(0, 5, "12:05 AM"), (12, 0, "12:00 PM"), (20, 6, "8:06 PM")])
    func formatsTwelveHourClock(hour: Int, minute: Int, expected: String) throws {
        let date = try #require(Calendar.chopped.date(from: DateComponents(year: 2026, month: 10, day: 23, hour: hour, minute: minute)))
        #expect(Fmt.clock(date) == expected)
    }
}

@Suite struct GlyphTests {
    @Test(arguments: Glyph.allCases)
    func drawsInsideItsViewBox(glyph: Glyph) {
        let spec = glyph.spec
        let bounds = spec.path().boundingRect
        #expect(bounds.width > 0)
        #expect(CGRect(origin: .zero, size: spec.viewBox).insetBy(dx: -0.5, dy: -0.5).contains(bounds))
    }

    @Test func fallsBackToTargetForUnknownTrackerIcons() {
        #expect(Glyph.tracker("book") == .book)
        #expect(Glyph.tracker("play") == .target)
        #expect(Glyph.tracker(nil) == .target)
    }

    @Test func parsesRelativeCommandsAndImplicitRepeats() {
        let relative = SVGPath.parse("M2 2l10 10h5v-3")
        let absolute = SVGPath.parse("M2 2L12 12H17V9")
        #expect(relative == absolute)
        #expect(SVGPath.parse("M0 0 5 5 10 0") == SVGPath.parse("M0 0L5 5L10 0"))
    }
}
