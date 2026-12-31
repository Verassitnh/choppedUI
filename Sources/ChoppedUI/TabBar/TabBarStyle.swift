import SwiftUI
import UIKit

public struct TabLabel: View {
    let title: String
    let glyph: TabGlyph
    let isSelected: Bool
    let completion: TabCompletion

    public init(_ title: String, glyph: TabGlyph, isSelected: Bool, completion: TabCompletion = .none) {
        self.title = title
        self.glyph = glyph
        self.isSelected = isSelected
        self.completion = completion
    }

    public var body: some View {
        Label { Text(title) } icon: { glyph.image(isSelected: isSelected, completion: completion) }
    }
}

extension View {
    public func choppedTabBar<Selection: Hashable>(selection: Selection, tabs: [(id: Selection, glyph: TabGlyph)]) -> some View {
        tint(.white)
            .sensoryFeedback(.selection, trigger: selection)
            .onChange(of: selection) { _, selected in
                guard let index = tabs.firstIndex(where: { $0.id == selected }) else { return }
                TabVisit.play(tabs[index].glyph.motion, tabIndex: index)
            }
    }
}

@MainActor
enum TabVisit {
    private static let easeOut = CAMediaTimingFunction(controlPoints: 0.2, 0, 0, 1)
    private static let iconWidths: ClosedRange<CGFloat> = 14...40
    private static let sameIconDistance: CGFloat = 12

    static func play(_ motion: TabGlyph.VisitMotion, tabIndex: Int) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
        guard let bar = window.flatMap(tabBar) else { return }
        for icon in icons(in: bar, tabIndex: tabIndex) { icon.layer.add(animation(motion), forKey: "tabVisit") }
    }

    static func animation(_ motion: TabGlyph.VisitMotion) -> CAAnimation {
        switch motion {
        case .drop: group([track("transform.translation.y", [0, 3, -1, 0])], duration: 0.38)
        case .pop: group([track("transform.scale", [1, 0.84, 1.08, 1], isAdditive: false)], duration: 0.38)
        case .swing: group([track("transform.rotation.z", [0, 0.2, -0.14, 0.05, 0])], duration: 0.5)
        case .grow: group([track("transform.scale.y", [1, 0.62, 1.08, 1], isAdditive: false), track("transform.translation.y", [0, 3.6, -0.8, 0])], duration: 0.42)
        }
    }

    private static func track(_ keyPath: String, _ values: [CGFloat], isAdditive: Bool = true) -> CAKeyframeAnimation {
        let track = CAKeyframeAnimation(keyPath: keyPath)
        track.values = values
        track.timingFunctions = Array(repeating: easeOut, count: values.count - 1)
        track.isAdditive = isAdditive
        return track
    }

    private static func group(_ tracks: [CAAnimation], duration: CFTimeInterval) -> CAAnimation {
        let group = CAAnimationGroup()
        group.animations = tracks
        group.duration = duration
        return group
    }

    private static func tabBar(in view: UIView) -> UITabBar? {
        if let bar = view as? UITabBar, !bar.isHidden { return bar }
        return view.subviews.lazy.compactMap(tabBar).first
    }

    private static func icons(in bar: UITabBar, tabIndex: Int) -> [UIView] {
        let found = imageViews(in: bar).map { (view: $0, x: $0.convert(CGPoint(x: $0.bounds.midX, y: 0), to: bar).x) }
        let columns = columns(found.map(\.x), isRightToLeft: bar.effectiveUserInterfaceLayoutDirection == .rightToLeft)
        guard columns.indices.contains(tabIndex) else { return [] }
        return found.filter { abs($0.x - columns[tabIndex]) < sameIconDistance }.map(\.view)
    }

    static func columns(_ xs: [CGFloat], isRightToLeft: Bool) -> [CGFloat] {
        let distinct = xs.sorted().reduce(into: [CGFloat]()) { columns, x in
            if columns.last.map({ x - $0 >= sameIconDistance }) ?? true { columns.append(x) }
        }
        return isRightToLeft ? distinct.reversed() : distinct
    }

    private static func imageViews(in view: UIView) -> [UIImageView] {
        let own = (view as? UIImageView).flatMap { $0.image != nil && !$0.isHidden && iconWidths.contains($0.bounds.width) ? $0 : nil }
        return [own].compactMap { $0 } + view.subviews.flatMap(imageViews)
    }
}
