import SwiftUI

struct RevealWord: Equatable {
    var text: String
    var isStrong: Bool

    static func split(_ source: String, isComplete: Bool) -> [RevealWord] {
        let source = source.replacing(#/(^|\n)[ \t]*[-*] /#) { "\($0.output.1)•  " }
        var words: [RevealWord] = [], current = "", isStrong = false, isInSpace = false
        func finish() {
            if !current.isEmpty { words.append(RevealWord(text: current, isStrong: isStrong)) }
            (current, isInSpace) = ("", false)
        }
        var index = source.startIndex
        while index < source.endIndex {
            if source[index...].hasPrefix("**") {
                finish()
                isStrong.toggle()
                index = source.index(index, offsetBy: 2)
                continue
            }
            let character = source[index]
            if isInSpace, !character.isWhitespace { finish() }
            current.append(character)
            isInSpace = character.isWhitespace
            index = source.index(after: index)
        }
        if !isComplete, !isInSpace { current = "" }
        finish()
        return words
    }

    static func plain(_ source: String) -> String { split(source, isComplete: true).map(\.text).joined() }
}

private struct WordIndex: TextAttribute { let value: Int }

private struct BlurInRenderer: TextRenderer {
    let now: TimeInterval
    let births: [TimeInterval]
    let moves: Bool

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for run in layout.flatMap({ $0 }) {
            let progress = run[WordIndex.self].map { births.indices.contains($0.value) ? (now - births[$0.value]) / BlurInText.wordDuration : 0 } ?? 1
            guard progress < 1 else {
                context.draw(run)
                continue
            }
            let shown = 1 - pow(1 - max(0, progress), 3)
            var word = context
            word.opacity = shown
            if moves {
                word.addFilter(.blur(radius: BlurInText.blur * (1 - shown)))
                word.translateBy(x: 0, y: BlurInText.rise * (1 - shown))
            }
            word.draw(run)
        }
    }
}

private extension View {
    @ViewBuilder func blurringIn(at now: TimeInterval, births: [TimeInterval], moves: Bool) -> some View {
        if #available(iOS 18, *) { textRenderer(BlurInRenderer(now: now, births: births, moves: moves)) } else { self }
    }
}

@MainActor
@Observable
private final class Reveal {
    private(set) var births: [TimeInterval] = []
    private(set) var isSettled = false
    @ObservationIgnored var total = 0
    @ObservationIgnored var isComplete = false
    @ObservationIgnored private var task: Task<Void, Never>?

    func showEverything(_ count: Int) {
        births = Array(repeating: 0, count: count)
        isSettled = true
    }

    func run(onFinished: @escaping () -> Void) {
        guard task == nil, !isSettled else { return }
        task = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let waiting = self.total - self.births.count
                if waiting > 0 {
                    let now = Date.timeIntervalSinceReferenceDate
                    self.births.append(contentsOf: Array(repeating: now, count: BlurInText.wordsAtOnce(waiting: waiting)))
                } else if self.isComplete {
                    try? await Task.sleep(for: .seconds(BlurInText.wordDuration))
                    self.isSettled = true
                    onFinished()
                    return
                }
                try? await Task.sleep(for: .seconds(BlurInText.wordInterval))
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}

public struct BlurInText: View {
    let text: String
    let isComplete: Bool
    let animates: Bool
    let size: CGFloat
    let lineHeight: CGFloat
    let color: Color
    let onFinished: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var reveal = Reveal()

    static let wordDuration: TimeInterval = 0.3
    static let wordInterval: TimeInterval = 0.04
    static let blur: CGFloat = 4
    static let rise: CGFloat = 4
    private static let mostSecondsBehind = 1.2

    public init(_ text: String, isComplete: Bool = true, animates: Bool = true, size: CGFloat = 16, lineHeight: CGFloat = 22, color: Color = CH.text, onFinished: @escaping () -> Void = {}) {
        self.text = text
        self.isComplete = isComplete
        self.animates = animates
        self.size = size
        self.lineHeight = lineHeight
        self.color = color
        self.onFinished = onFinished
    }

    static func wordsAtOnce(waiting: Int) -> Int { max(1, min(waiting, Int((Double(waiting) * wordInterval / mostSecondsBehind).rounded(.up)))) }

    public var body: some View {
        let words = RevealWord.split(text, isComplete: isComplete)
        TimelineView(.animation(paused: reveal.isSettled)) { context in
            let now = context.date.timeIntervalSinceReferenceDate
            styled(Array(words.prefix(reveal.births.count)), at: now)
                .geist(size, .medium, lineHeight: lineHeight)
                .foregroundStyle(color)
                .blurringIn(at: now, births: reveal.births, moves: !reduceMotion)
        }
        .accessibilityElement()
        .accessibilityLabel(RevealWord.plain(text))
        .onAppear {
            (reveal.total, reveal.isComplete) = (words.count, isComplete)
            if animates { reveal.run(onFinished: onFinished) } else { reveal.showEverything(words.count) }
        }
        .onChange(of: words.count) { reveal.total = $1 }
        .onChange(of: isComplete) { reveal.isComplete = $1 }
        .onDisappear { reveal.stop() }
    }

    private func styled(_ words: [RevealWord], at now: TimeInterval) -> Text {
        var result = Text(verbatim: ""), settled = "", settledIsStrong = false
        func flush() {
            if !settled.isEmpty { result = result + piece(settled, settledIsStrong) }
            settled = ""
        }
        for (index, word) in words.enumerated() {
            if now - reveal.births[index] >= Self.wordDuration {
                if word.isStrong != settledIsStrong { flush() }
                settledIsStrong = word.isStrong
                settled += word.text
            } else {
                flush()
                result = result + piece(word.text, word.isStrong).customAttribute(WordIndex(value: index))
            }
        }
        flush()
        return result
    }

    private func piece(_ text: String, _ isStrong: Bool) -> Text { Text(verbatim: text).font(.geist(size, isStrong ? .bold : .medium)) }
}
