import SwiftUI

struct PourShape: Shape {
    let level: Double
    let amplitude: Double
    let phase: Double

    func path(in rect: CGRect) -> Path {
        let surface = -amplitude + (rect.height + 2 * amplitude) * level
        let swell = amplitude * sin(.pi * min(1, level * 1.15))
        var path = Path()
        let steps = 32
        for i in 0...steps {
            let x = rect.width * Double(i) / Double(steps)
            let y = surface + swell * (0.7 * sin(x / 38 + phase) + 0.3 * sin(x / 17 - phase * 1.3))
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

struct DrainFrame {
    static let waveHeight = 24.0
    private static let pourDuration = 1.8
    private static let pourCurve = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.7, y: 0),
                                                    endControlPoint: UnitPoint(x: 0.84, y: 0))
    private static let waveSpeed = 14.5
    private static let tickStagger = 0.015
    private static let tickFade = 0.12
    private static let overflowDelay = 0.35
    private static let overflowStagger = 0.18
    private static let overflowPop = 2.25
    private static let reducedDuration = 0.2

    let level: Double
    let wavePhase: Double
    let bezel: Double
    let squash: Double
    let elapsed: Double
    let reduceMotion: Bool

    static let settled = DrainFrame(elapsed: .infinity, reduceMotion: true)

    init(elapsed: Double, reduceMotion: Bool) {
        self.elapsed = elapsed
        self.reduceMotion = reduceMotion
        if reduceMotion {
            let progress = min(1, max(0, elapsed / Self.reducedDuration))
            level = progress
            bezel = progress
            wavePhase = 0
            squash = 0
            return
        }
        let raw = min(1, max(0, elapsed / Self.pourDuration))
        level = Self.pourCurve.value(at: raw)
        bezel = min(1, level * 1.1)
        wavePhase = elapsed * Self.waveSpeed
        let landed = elapsed - Self.pourDuration
        squash = landed > 0 ? 0.045 * exp(-7 * landed) * sin(2 * .pi * 3.2 * landed) : 0
    }

    static func duration(overflow: Int, reduceMotion: Bool) -> Double {
        if reduceMotion { return reducedDuration }
        return sweepEnd + overflowDelay + Double(max(0, overflow - 1)) * overflowStagger + 1.1
    }

    private static var sweepEnd: Double { pourDuration + 19 * tickStagger + tickFade }

    func tick(_ index: Int, overflow: Int, accentHex: String) -> (color: Color, scaleY: Double) {
        if reduceMotion {
            let lit = index < overflow
            return (lit ? Color(hex: accentHex) : Color.mix(accentHex, Drained.tickHex, level), 1)
        }
        let startOver = Self.sweepEnd + Self.overflowDelay + Double(index) * Self.overflowStagger
        if index < overflow, elapsed >= startOver {
            let tau = elapsed - startOver
            return (Color(hex: accentHex), 1 + (Self.overflowPop - 1) * exp(-5.5 * tau) * abs(sin(12 * tau)))
        }
        let tau = elapsed - Self.pourDuration - Double(index) * Self.tickStagger
        guard tau > 0 else { return (Color(hex: accentHex), 1) }
        let hop = 0.8 * exp(-10 * tau) * abs(sin(16 * tau))
        return (Color.mix(accentHex, Drained.tickHex, tau / Self.tickFade), 1 + hop)
    }
}

public struct DrainStrip: View {
    let frame: DrainFrame
    let overflow: Int
    let accentHex: String
    let height: CGFloat

    public init(progress: Double, accentHex: String, height: CGFloat = 6) {
        self.init(frame: .settled, overflow: Drained.overflowTicks(progress: progress), accentHex: accentHex, height: height)
    }

    init(frame: DrainFrame, overflow: Int, accentHex: String, height: CGFloat = 6) {
        self.frame = frame
        self.overflow = overflow
        self.accentHex = accentHex
        self.height = height
    }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<20, id: \.self) { i in
                let tick = frame.tick(i, overflow: overflow, accentHex: accentHex)
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(tick.color)
                    .frame(height: height)
                    .frame(maxWidth: .infinity)
                    .scaleEffect(x: 1, y: tick.scaleY)
            }
        }
        .accessibilityElement()
        .accessibilityValue("Over goal")
    }
}
