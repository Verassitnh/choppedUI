import SwiftUI

public enum Glyph: String, CaseIterable, Identifiable, Sendable {
    case target, people, pulse, mail, book, music

    case clock, bars, plus, close, check, minus
    case chevronRight, chevronLeft, arrowUp, arrowRight
    case swap, play, cup, person

    case bowl, fork, shaker, sunrise, moon
    case basket, calendar, camera, mic, search, link, plug, copy, bookmark, bookmarkFilled, pencil, redo, menu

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
        case .bowl: GlyphSpec([.path("M3 11h18c0 4.5-3 8-6.5 8h-5C6 19 3 15.5 3 11Z"), .path("M9 3.5c-1 1.2 1 2.3 0 3.5M14 3.5c-1 1.2 1 2.3 0 3.5")])
        case .fork: GlyphSpec([.path("M5 3v5c0 1.7 1.3 3 3 3s3-1.3 3-3V3M8 3v18M17 21v-7h-2.5c0-5 0.5-9 2.5-11Z")])
        case .shaker: GlyphSpec([.path("M6 8h12l-1.5 12.5h-9Z"), .path("M5 8l1-3h9M14 5l1.5-3M6.7 13.5h10.6")])
        case .sunrise: GlyphSpec([.path("M7 17c0-2.8 2.2-5 5-5s5 2.2 5 5"), .path("M2.5 17H4M20 17h1.5M5.3 10.3l1 1M18.7 10.3l-1 1M12 6v2M3 21h18")])
        case .moon: GlyphSpec([.path("M20 14.5C18.9 18.3 15.6 21 11.7 21 6.9 21 3 17.1 3 12.3 3 8.4 5.7 5.1 9.5 4 8.2 8 9.5 11 11.5 12.8 13.6 14.9 16.8 15.6 20 14.5Z")])
        case .basket: GlyphSpec([.path("M4 9h16l-1.7 9.2c-0.2 1-1 1.8-2 1.8H7.7c-1 0-1.8-0.8-2-1.8Z"), .path("M8 9l3-5.5M16 9l-3-5.5")])
        case .calendar: GlyphSpec([.rect(3.5, 5, 17, 15.5, 3), .path("M3.5 10h17M8 3v4M16 3v4")])
        case .camera: GlyphSpec([.path("M3 8.5C3 7.7 3.7 7 4.5 7h3L9 4.5h6L16.5 7h3c0.8 0 1.5 0.7 1.5 1.5v9c0 0.8-0.7 1.5-1.5 1.5h-15C3.7 19 3 18.3 3 17.5Z"), .circle(12, 12.8, 3.5)])
        case .mic: GlyphSpec([.rect(9, 3, 6, 11, 3), .path("M5.5 11.5c0 3.6 2.9 6.5 6.5 6.5s6.5-2.9 6.5-6.5M12 18v3")])
        case .search: GlyphSpec(strokeWidth: 2.2, [.circle(10.5, 10.5, 6.5), .path("M15.5 15.5 21 21")])
        case .link: GlyphSpec([.path("M10 14c1.8 1.8 4.7 1.9 6.5 0.3l3-3c1.8-1.8 1.8-4.6 0-6.4s-4.6-1.8-6.4 0L11.8 6.2"),
                               .path("M14 10c-1.8-1.8-4.7-1.9-6.5-0.3l-3 3c-1.8 1.8-1.8 4.6 0 6.4s4.6 1.8 6.4 0L12.2 17.8")])
        case .plug: GlyphSpec([.path("M9 3v5M15 3v5M6 8h12v3c0 3.3-2.7 6-6 6s-6-2.7-6-6ZM12 17v4")])
        case .copy: GlyphSpec([.rect(8.5, 8.5, 12, 12, 3), .path("M15.5 8.5v-2c0-1.7-1.3-3-3-3h-6c-1.7 0-3 1.3-3 3v6c0 1.7 1.3 3 3 3h2")])
        case .bookmark: GlyphSpec([.path("M6.5 3.5h11v17L12 16.5l-5.5 4Z")])
        case .bookmarkFilled: GlyphSpec(fill: true, [.path("M6.5 2.5h11c0.6 0 1 0.4 1 1v17.9L12 17l-6.5 4.4V3.500c0-0.6 0.4-1 1-1Z")])
        case .pencil: GlyphSpec([.path("M4 20l1-4.500L16 4.500l3.500 3.500L8.500 19Z"), .path("M13.500 7l3.500 3.500")])
        case .menu: GlyphSpec([.path("M3.500 8.500h17M3.500 15.500h10.500")])
        case .redo: GlyphSpec([.path("M4 5v5h5M4.500 10C5.600 6.500 8.700 4 12.300 4 16.600 4 20 7.500 20 12s-3.400 8-7.700 8c-3.900 0-7.200-2.700-8-6")])
        case .swap: GlyphSpec(strokeWidth: 2.2, [.path("M4 8h15M15 4l4 4-4 4M20 16H5M9 12l-4 4 4 4")])
        case .play: GlyphSpec(viewBox: CGSize(width: 16, height: 18), fill: true,
                              [.path("M2 1.8c0-1 1.1-1.6 2-1.1l10.7 6.9c.8.5.8 1.7 0 2.2L4 16.7c-.9.5-2-.1-2-1.1z")])
        }
    }
}
