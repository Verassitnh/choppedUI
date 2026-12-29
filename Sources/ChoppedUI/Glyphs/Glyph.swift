import SwiftUI

public enum Glyph: String, CaseIterable, Identifiable, Sendable {
    case target, people, pulse, mail, book, music

    case clock, bars, plus, close, check, minus
    case chevronRight, chevronLeft, arrowUp, arrowRight
    case swap, play, cup, person

    public var id: String { rawValue }

    public static let trackerIcons: [Glyph] = [.target, .people, .pulse, .mail, .book, .music]

    public static func tracker(_ key: String?) -> Glyph {
        key.flatMap(Glyph.init(rawValue:)).flatMap { trackerIcons.contains($0) ? $0 : nil } ?? .target
    }

    var spec: GlyphSpec {
        switch self {
        case .target: GlyphSpec([.circle(12, 12, 9), .circle(12, 12, 5), .dot(12, 12, 1.2)])
        case .people: GlyphSpec([.circle(9, 8, 3.2), .path("M3 19c0-3.3 2.7-5.5 6-5.5s6 2.2 6 5.5"),
                                 .circle(16.5, 9, 2.6), .path("M16.8 13.6c2.5.2 4.2 2 4.2 4.4")])
        case .pulse: GlyphSpec([.path("M2.5 12h4l2.5-6.5 4.5 13 2.5-6.5h5.5")])
        case .mail: GlyphSpec([.rect(3, 5, 18, 14, 2.5), .path("M3.8 6.6 12 12.8l8.2-6.2")])
        case .book: GlyphSpec([.path("M12 6.5C10 5 7 4.5 3.5 5v13c3.5-.5 6.5 0 8.5 1.5 2-1.5 5-2 8.5-1.5V5C17 4.5 14 5 12 6.5Z"),
                               .path("M12 6.5v13")])
        case .music: GlyphSpec([.path("M9 18V6l11-2v12"), .circle(6, 18, 3), .circle(17, 16, 3)])
        case .clock: GlyphSpec([.circle(12, 12, 9), .path("M12 7v5l3 2")])
        case .bars: GlyphSpec([.path("M5 20v-6M12 20V5M19 20v-9")])
        case .plus: GlyphSpec(viewBox: CGSize(width: 16, height: 16), strokeWidth: 2.2, [.path("M8 1.5v13M1.5 8h13")])
        case .close: GlyphSpec(viewBox: CGSize(width: 14, height: 14), strokeWidth: 2.2, [.path("M2 2l10 10M12 2 2 12")])
        case .check: GlyphSpec(viewBox: CGSize(width: 16, height: 12), strokeWidth: 2.4, [.path("M1.5 6.5 6 11 14.5 1.5")])
        case .minus: GlyphSpec(viewBox: CGSize(width: 14, height: 14), [.path("M1 7h12")])
        case .chevronRight: GlyphSpec([.path("M9 5l7 7-7 7")])
        case .chevronLeft: GlyphSpec([.path("M15 5l-7 7 7 7")])
        case .arrowUp: GlyphSpec([.path("M12 19V5M5 12l7-7 7 7")])
        case .arrowRight: GlyphSpec([.path("M5 12h14M12 5l7 7-7 7")])
        case .cup: GlyphSpec([.path("M4 10h12v4c0 3.3-2.7 6-6 6s-6-2.7-6-6v-4Z"),
                              .path("M16 11h1.5c1.4 0 2.5 1.1 2.5 2.5S18.9 16 17.5 16H16"), .path("M8 3.5v3M12 3.5v3")])
        case .person: GlyphSpec([.circle(12, 8, 4), .path("M4.5 20c.8-3.5 3.8-5.5 7.5-5.5s6.7 2 7.5 5.5")])
        case .swap: GlyphSpec(strokeWidth: 2.2, [.path("M4 8h15M15 4l4 4-4 4M20 16H5M9 12l-4 4 4 4")])
        case .play: GlyphSpec(viewBox: CGSize(width: 16, height: 18), fill: true,
                              [.path("M2 1.8c0-1 1.1-1.6 2-1.1l10.7 6.9c.8.5.8 1.7 0 2.2L4 16.7c-.9.5-2-.1-2-1.1z")])
        }
    }
}
