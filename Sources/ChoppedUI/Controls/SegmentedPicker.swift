import SwiftUI

public struct SegmentedPicker<Option: Hashable>: View {
    public struct Style: Sendable {
        let fontSize, tracking, lineHeight: CGFloat
        let verticalPadding: CGFloat
        let horizontalPadding: CGFloat?
        let spacing, cornerRadius: CGFloat
        let selectedText, unselectedText, selectedFill: Color
        let selectionSlides, hasTrack: Bool

        public static var filled: Style {
            Style(fontSize: 12, tracking: 0.06, lineHeight: 16, verticalPadding: 10, horizontalPadding: nil,
                  spacing: 4, cornerRadius: 12, selectedText: .black, unselectedText: CH.textSecondary,
                  selectedFill: CH.text, selectionSlides: true, hasTrack: true)
        }

        public static var quiet: Style {
            Style(fontSize: 12, tracking: 0.04, lineHeight: 16, verticalPadding: 6, horizontalPadding: 10,
                  spacing: 2, cornerRadius: 12, selectedText: .white, unselectedText: ChartColor.dim,
                  selectedFill: .white.opacity(0.10), selectionSlides: true, hasTrack: false)
        }

        public static var small: Style {
            Style(fontSize: 10, tracking: 0.06, lineHeight: 14, verticalPadding: 5, horizontalPadding: 9,
                  spacing: 2, cornerRadius: 10, selectedText: .white, unselectedText: ChartColor.dim,
                  selectedFill: .white.opacity(0.10), selectionSlides: false, hasTrack: false)
        }
    }

    let options: [Option]
    let selection: Option
    let style: Style
    let title: (Option) -> String
    let onSelect: (Option) -> Void
    @Namespace private var namespace

    public init(_ options: [Option], selection: Option, style: Style, title: @escaping (Option) -> String,
                onSelect: @escaping (Option) -> Void) {
        self.options = options
        self.selection = selection
        self.style = style
        self.title = title
        self.onSelect = onSelect
    }

    public var body: some View {
        HStack(spacing: style.spacing) {
            ForEach(options, id: \.self) { segment($0) }
        }
        .padding(style.hasTrack ? 4 : 0)
        .background {
            if style.hasTrack { RoundedRectangle(cornerRadius: 16, style: .continuous).fill(CH.raised) }
        }
    }

    private func segment(_ option: Option) -> some View {
        let isSelected = option == selection
        return Button { onSelect(option) } label: {
            Text(title(option))
                .geistMono(style.fontSize, isSelected ? .semibold : .medium, tracking: style.tracking, lineHeight: style.lineHeight)
                .foregroundStyle(isSelected ? AnyShapeStyle(style.selectedText) : AnyShapeStyle(.unselected(style.unselectedText)))
                .frame(maxWidth: style.horizontalPadding == nil ? .infinity : nil)
                .padding(.vertical, style.verticalPadding)
                .padding(.horizontal, style.horizontalPadding ?? 0)
                .background {
                    if isSelected { selectionBackground }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressScale)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder private var selectionBackground: some View {
        let shape = RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous).fill(style.selectedFill)
        if style.selectionSlides {
            shape.matchedGeometryEffect(id: "selection", in: namespace)
        } else {
            shape
        }
    }
}
