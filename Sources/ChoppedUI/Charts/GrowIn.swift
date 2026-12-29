import SwiftUI

struct GrowGroup<Content: View>: View {
    @State private var hasAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.skipsEntranceMotion) private var skipsEntranceMotion
    @ViewBuilder let content: (Bool) -> Content

    var body: some View {
        content(hasAppeared || reduceMotion || skipsEntranceMotion)
            .onAppear { hasAppeared = true }
    }
}

extension View {
    func growIn(_ grown: Bool, axis: Axis = .vertical, delay: Double = 0) -> some View {
        scaleEffect(x: axis == .horizontal && !grown ? 0.001 : 1,
                    y: axis == .vertical && !grown ? 0.001 : 1,
                    anchor: axis == .vertical ? .bottom : .leading)
            .animation(Motion.grow.delay(delay), value: grown)
    }
}

struct GrowBar: View {
    let height: CGFloat
    let color: Color
    @State private var hasAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.skipsEntranceMotion) private var skipsEntranceMotion

    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(color)
            .frame(height: hasAppeared || skipsEntranceMotion ? height : 0)
            .frame(height: height, alignment: .bottom)
            .onAppear { withAnimation(reduceMotion ? nil : Motion.grow) { hasAppeared = true } }
            .animation(reduceMotion ? nil : Motion.spring, value: height)
    }
}

public struct DotView: View {
    let color: Color
    let size: CGFloat

    public init(color: Color, size: CGFloat = 6) {
        self.color = color
        self.size = size
    }

    public var body: some View { Circle().fill(color).frame(width: size, height: size) }
}

enum TextAnchor { case start, middle, end }

extension View {
    func svgPlaced(x: CGFloat, baseline: CGFloat, anchor: TextAnchor = .start) -> some View {
        fixedSize()
            .alignmentGuide(.leading) { d in
                switch anchor {
                case .start: -x
                case .middle: -(x - d.width / 2)
                case .end: -(x - d.width)
                }
            }
            .alignmentGuide(.top) { d in -(baseline - d[.firstTextBaseline]) }
    }
}
