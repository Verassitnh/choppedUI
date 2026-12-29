import SwiftUI

public struct LiveTimerText: View {
    let start: Date
    let countdownTo: Date?
    let now: Date
    @Environment(\.timersAreFrozen) private var isFrozen

    public init(start: Date, countdownTo: Date? = nil, now: Date) {
        self.start = start
        self.countdownTo = countdownTo
        self.now = now
    }

    public var body: some View {
        text.monospacedDigit()
    }

    private var text: Text {
        guard let countdownTo else {
            return isFrozen ? Text(Fmt.timer(now.timeIntervalSince(start)))
                            : Text(timerInterval: start...Date.distantFuture, countsDown: false)
        }
        let sign = Text(now >= countdownTo ? "+" : "")
        return isFrozen ? sign + Text(Fmt.timer(abs(countdownTo.timeIntervalSince(now))))
                        : sign + Text(countdownTo, style: .timer)
    }
}
