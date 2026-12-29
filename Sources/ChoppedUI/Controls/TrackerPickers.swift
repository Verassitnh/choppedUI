import SwiftUI

public struct GlyphPicker: View {
    @Binding var selection: Glyph
    let options: [Glyph]
    let accent: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(selection: Binding<Glyph>, options: [Glyph] = Glyph.trackerIcons, accent: Color) {
        _selection = selection
        self.options = options
        self.accent = accent
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element) { index, glyph in
                if index > 0 { Spacer(minLength: 4) }
                let isSelected = glyph == selection
                Button { withAnimation(reduceMotion ? nil : .pickerChange) { selection = glyph } } label: {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isSelected ? accent : CH.raised)
                        .frame(width: 52, height: 52)
                        .overlay { GlyphView(glyph, size: 20, color: isSelected ? .black : CH.textSecondary) }
                }
                .buttonStyle(.pressScale)
                .accessibilityLabel(glyph.rawValue.capitalized)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

public struct ColorSwatchPicker: View {
    @Binding var selection: TrackerColor
    let options: [TrackerColor]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(selection: Binding<TrackerColor>, options: [TrackerColor] = TrackerColor.picker) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, color in
                if index > 0 { Spacer(minLength: 2) }
                let isSelected = color.accentHex == selection.accentHex
                Button { withAnimation(reduceMotion ? nil : .pickerChange) { selection = color } } label: {
                    ZStack {
                        Circle().strokeBorder(CH.text, lineWidth: 2)
                            .opacity(isSelected ? 1 : 0)
                            .scaleEffect(isSelected ? 1 : 0.8)
                        Circle().fill(color.accent)
                            .frame(width: isSelected ? 24 : 28, height: isSelected ? 24 : 28)
                    }
                    .frame(width: 34, height: 34)
                    .contentShape(Circle())
                }
                .buttonStyle(.pressScale)
                .accessibilityLabel(color.key.capitalized)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

extension Animation {
    public static var pickerChange: Animation { .smooth(duration: 0.3) }
}
