import SwiftUI

enum SVGPath {
    static func parse(_ d: String) -> Path {
        var path = Path()
        var tokens = Tokenizer(d)
        var current = CGPoint.zero, start = CGPoint.zero
        var lastControl: CGPoint?
        var command: Character = "M"

        while let next = tokens.peekCommand() ?? (tokens.hasNumber ? command : nil) {
            if tokens.peekCommand() != nil { tokens.consumeCommand() }
            let rel = next.isLowercase
            let c = Character(next.uppercased())
            func pt() -> CGPoint {
                let x = tokens.number(), y = tokens.number()
                return rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
            }
            switch c {
            case "M":
                current = pt(); start = current; path.move(to: current)
                command = rel ? "l" : "L"
                lastControl = nil
                continue
            case "L": current = pt(); path.addLine(to: current); lastControl = nil
            case "H":
                let x = tokens.number(); current.x = rel ? current.x + x : x
                path.addLine(to: current); lastControl = nil
            case "V":
                let y = tokens.number(); current.y = rel ? current.y + y : y
                path.addLine(to: current); lastControl = nil
            case "C":
                let c1 = pt(), c2 = pt(), end = pt()
                path.addCurve(to: end, control1: c1, control2: c2)
                lastControl = c2; current = end
            case "S":
                let c1 = lastControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let c2 = pt(), end = pt()
                path.addCurve(to: end, control1: c1, control2: c2)
                lastControl = c2; current = end
            case "Q":
                let c1 = pt(), end = pt()
                path.addQuadCurve(to: end, control: c1)
                lastControl = c1; current = end
            case "T":
                let c1 = lastControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let end = pt()
                path.addQuadCurve(to: end, control: c1)
                lastControl = c1; current = end
            case "Z":
                path.closeSubpath(); current = start; lastControl = nil
            default:
                return path
            }
            command = next
        }
        return path
    }

    private struct Tokenizer {
        let chars: [Character]
        var i = 0
        init(_ s: String) { chars = Array(s) }

        mutating func skipSeparators() {
            while i < chars.count, chars[i] == " " || chars[i] == "," || chars[i] == "\n" { i += 1 }
        }

        mutating func peekCommand() -> Character? {
            skipSeparators()
            guard i < chars.count, chars[i].isLetter, chars[i] != "e", chars[i] != "E" else { return nil }
            return chars[i]
        }

        mutating func consumeCommand() { i += 1 }

        var hasNumber: Bool {
            mutating get {
                skipSeparators()
                guard i < chars.count else { return false }
                return chars[i].isNumber || chars[i] == "-" || chars[i] == "." || chars[i] == "+"
            }
        }

        mutating func number() -> CGFloat {
            skipSeparators()
            var s = ""
            var seenDot = false, seenExp = false
            if i < chars.count, chars[i] == "-" || chars[i] == "+" { s.append(chars[i]); i += 1 }
            while i < chars.count {
                let ch = chars[i]
                if ch.isNumber { s.append(ch) }
                else if ch == "." && !seenDot && !seenExp { seenDot = true; s.append(ch) }
                else if (ch == "e" || ch == "E") && !seenExp {
                    seenExp = true; s.append(ch)
                    if i + 1 < chars.count, chars[i + 1] == "-" || chars[i + 1] == "+" { i += 1; s.append(chars[i]) }
                } else { break }
                i += 1
            }
            return CGFloat(Double(s) ?? 0)
        }
    }
}
