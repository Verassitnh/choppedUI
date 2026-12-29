import Foundation

public enum Fmt {
    public static func hm(_ t: TimeInterval) -> String {
        let m = Int(max(0, t)) / 60
        return String(format: "%d:%02d", m / 60, m % 60)
    }

    public static func hms(_ t: TimeInterval) -> String {
        let s = Int(max(0, t))
        return String(format: "%02d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
    }

    public static func timer(_ t: TimeInterval) -> String {
        let s = Int(max(0, t))
        return s < 3600 ? String(format: "%d:%02d", s / 60, s % 60)
                        : String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
    }

    public static func delta(_ t: TimeInterval) -> String {
        (t < 0 ? minusSign : "+") + hm(abs(t))
    }

    public static func words(_ t: TimeInterval) -> String {
        let m = Int(max(0, t)) / 60
        if m < 60 { return "\(m)m" }
        return m % 60 == 0 ? "\(m / 60)h" : "\(m / 60)h \(m % 60)m"
    }

    public static func goal(minutes: Int) -> String { words(TimeInterval(minutes * 60)) }

    public static func percent(_ f: Double) -> String { "\(Int((f * 100).rounded()))%" }

    public static func signedPercent(_ value: Double, vs base: Double) -> String? {
        guard base > 0 else { return nil }
        let p = Int(((value - base) / base * 100).rounded())
        return (p < 0 ? minusSign : "+") + "\(abs(p))%"
    }

    public static func clockParts(_ d: Date, calendar: Calendar = .chopped) -> (time: String, meridiem: String) {
        let c = calendar.dateComponents([.hour, .minute], from: d)
        let h = c.hour ?? 0
        return ("\(h % 12 == 0 ? 12 : h % 12):" + String(format: "%02d", c.minute ?? 0), h < 12 ? "AM" : "PM")
    }

    public static func clock(_ d: Date, calendar: Calendar = .chopped) -> String {
        let p = clockParts(d, calendar: calendar)
        return "\(p.time) \(p.meridiem)"
    }

    public static func time(_ d: Date, calendar: Calendar = .chopped) -> String {
        let c = calendar.dateComponents([.hour, .minute], from: d)
        return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
    }

    private static let minusSign = "\u{2212}"
}

extension Calendar {
    public static var chopped: Calendar {
        var c = Calendar.current
        c.firstWeekday = 1
        c.minimumDaysInFirstWeek = 1
        return c
    }
}
