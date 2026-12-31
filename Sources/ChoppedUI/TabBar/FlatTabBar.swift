import SwiftUI

public struct FlatTabBar<Selection: Hashable>: View {
    public struct Item {
        let id: Selection
        let title: String
        let glyph: TabGlyph
        let completion: TabCompletion

        public init(id: Selection, title: String, glyph: TabGlyph, completion: TabCompletion = .none) {
            self.id = id
            self.title = title
            self.glyph = glyph
            self.completion = completion
        }
    }

    let items: [Item]
    let selection: Selection
    let select: (Selection) -> Void

    public init(items: [Item], selection: Selection, select: @escaping (Selection) -> Void) {
        self.items = items
        self.selection = selection
        self.select = select
    }

    public static var roomAboveScreenEdge: CGFloat { bottom + height + 8 }
    private static var height: CGFloat { 44 }
    private static var bottom: CGFloat { 26 }
    private static var pillWidth: CGFloat { 62 }

    public var body: some View {
        HStack(spacing: 0) { ForEach(items, id: \.id, content: button) }
            .padding(.horizontal, 16)
            .padding(.bottom, Self.bottom)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }

    private func button(_ item: Item) -> some View {
        let isSelected = item.id == selection
        return Button { select(item.id) } label: {
            item.glyph.image(isSelected: isSelected, completion: item.completion).renderingMode(.template).foregroundStyle(.white.opacity(isSelected ? 1 : 0.55))
                .frame(maxWidth: .infinity)
                .frame(height: Self.height)
                .background { if isSelected { Capsule().fill(.white.opacity(0.12)).frame(width: Self.pillWidth, height: Self.height - 4) } }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
