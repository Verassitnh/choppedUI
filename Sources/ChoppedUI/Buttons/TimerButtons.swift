import SwiftUI

public struct PlayButton: View {
    let size: CGFloat
    let background: Color
    let foreground: Color
    let action: (() -> Void)?

    public init(size: CGFloat = 40, background: Color = .black, foreground: Color = .white, action: (() -> Void)? = nil) {
        self.size = size
        self.background = background
        self.foreground = foreground
        self.action = action
    }

    public var body: some View {
        OptionalButton(action: action) {
            Circle()
                .fill(background)
                .frame(width: size, height: size)
                .overlay { OpticallyCentredPlay(circle: size, color: foreground) }
                .contentShape(Circle())
                .accessibilityLabel("Start")
        }
    }
}

struct OpticallyCentredPlay: View {
    let circle: CGFloat
    let color: Color

    var body: some View {
        GlyphView(.play, size: (circle * 0.32).rounded(), color: color)
            .offset(x: circle * 0.03)
    }
}

public struct StopButton: View {
    let size: CGFloat
    let accent: Color
    let background: Color
    let action: (() -> Void)?

    public init(size: CGFloat = 52, accent: Color, background: Color = .black, action: (() -> Void)? = nil) {
        self.size = size
        self.accent = accent
        self.background = background
        self.action = action
    }

    public var body: some View {
        let square = (size * 0.3).rounded()
        OptionalButton(action: action) {
            Circle()
                .fill(background)
                .frame(width: size, height: size)
                .overlay {
                    RoundedRectangle(cornerRadius: 4, style: .continuous).fill(accent).frame(width: square, height: square)
                }
                .contentShape(Circle())
                .accessibilityLabel("Stop")
        }
    }
}

public struct SwapButton: View {
    let size: CGFloat
    let foreground: Color
    let background: Color
    let action: (() -> Void)?

    public init(size: CGFloat = 52, foreground: Color, background: Color = .black, action: (() -> Void)? = nil) {
        self.size = size
        self.foreground = foreground
        self.background = background
        self.action = action
    }

    public var body: some View {
        OptionalButton(action: action) {
            Circle()
                .fill(background)
                .frame(width: size, height: size)
                .overlay { GlyphView(.swap, size: (size * 0.42).rounded(), color: foreground) }
                .contentShape(Circle())
                .accessibilityLabel("Switch tracker")
        }
    }
}

public struct BreakSwitchControl: View {
    let accent: Color
    let takeBreak: () -> Void
    let openSwitcher: () -> Void

    public init(accent: Color, takeBreak: @escaping () -> Void, openSwitcher: @escaping () -> Void) {
        self.accent = accent
        self.takeBreak = takeBreak
        self.openSwitcher = openSwitcher
    }

    public var body: some View {
        VStack(spacing: 0) {
            half(.cup, label: "Take a break", action: takeBreak)
            Color.white.opacity(0.14).frame(width: 22, height: 1)
            half(.swap, label: "Switch tracker", action: openSwitcher)
        }
        .padding(.vertical, 6)
        .background(.black, in: Capsule())
    }

    private func half(_ glyph: Glyph, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            GlyphView(glyph, size: 22, color: accent, strokeWidth: 2.5)
                .frame(width: 52, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressScale)
        .accessibilityLabel(label)
    }
}

public struct CardActionButton: View {
    public enum Mode: Equatable, Sendable {
        case play, cancel, done

        var label: String {
            switch self {
            case .play: "Start"
            case .cancel: "Cancel scheduled switch"
            case .done: "Switched"
            }
        }
    }

    let mode: Mode
    let size: CGFloat
    let action: () -> Void

    public init(mode: Mode, size: CGFloat = 40, action: @escaping () -> Void) {
        self.mode = mode
        self.size = size
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Circle()
                .fill(.black)
                .frame(width: size, height: size)
                .overlay {
                    ZStack {
                        OpticallyCentredPlay(circle: size, color: .white)
                            .modifier(IconSwap(on: mode == .play))
                        GlyphView(.close, size: (size * 0.3).rounded(), color: .white)
                            .modifier(IconSwap(on: mode == .cancel))
                        GlyphView(.check, size: (size * 0.4).rounded(), color: CH.up, strokeWidth: 2.4)
                            .scaleEffect(mode == .done ? 1 : 0.25)
                            .animation(CardMotion.checkPop, value: mode)
                            .blur(radius: mode == .done ? 0 : 8)
                            .opacity(mode == .done ? 1 : 0)
                            .animation(CardMotion.check, value: mode)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.pressScale)
        .disabled(mode == .done)
        .accessibilityLabel(mode.label)
    }
}

private struct IconSwap: ViewModifier {
    let on: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(on ? 1 : 0.25)
            .blur(radius: on ? 0 : 2)
            .opacity(on ? 1 : 0)
            .animation(CardMotion.swap, value: on)
    }
}
