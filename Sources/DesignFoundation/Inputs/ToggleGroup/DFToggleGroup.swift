import SwiftUI

public struct DFToggleGroupOption: Identifiable, Hashable, Sendable {
    public let id: String
    public let label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

/// A row of independent on/off toggle chips (e.g. a "select any that apply" filter bar) —
/// multi-select sibling of `DFRadioPickerView`'s single-select list. Wraps `DFChip(.selectable)`
/// in a plain `Button` and owns no visual styling of its own; `.dfChipStyle` controls appearance.
public struct DFToggleGroup: View {
    private let options: [DFToggleGroupOption]
    private let selection: Binding<Set<String>>

    @Environment(\.dfTheme) private var theme

    public init(options: [DFToggleGroupOption], selection: Binding<Set<String>>) {
        self.options = options
        self.selection = selection
    }

    /// Programmatically toggles the option with the given id — exposed so callers (and tests)
    /// can drive selection without simulating a tap gesture. Works even for an id not present
    /// in `options`, matching `DFRadioPickerView.select(optionID:)`'s unconditional-binding-write behavior.
    public func toggle(optionID: String) {
        if selection.wrappedValue.contains(optionID) {
            selection.wrappedValue.remove(optionID)
        } else {
            selection.wrappedValue.insert(optionID)
        }
    }

    public var body: some View {
        DFToggleGroupFlowLayout(spacing: theme.spacing.sm) {
            ForEach(options) { option in
                Button {
                    toggle(optionID: option.id)
                } label: {
                    DFChip(.selectable(option.label), isSelected: selection.wrappedValue.contains(option.id))
                }
                .buttonStyle(.plain)
                // Explicit label replaces the default auto-combination, which would otherwise
                // append the chip's own accessibility label after the Button's — same reasoning
                // as DFRadioPickerView's identical pair of modifiers.
                .accessibilityLabel(option.label)
                .accessibilityAddTraits(selection.wrappedValue.contains(option.id) ? [.isSelected] : [])
            }
        }
    }
}

/// Pure row-breaking math shared by both `Layout` methods below, so the measure pass
/// (`sizeThatFits`) and the place pass (`placeSubviews`) can never disagree about where a row
/// wraps — they call this exact function with the exact same inputs instead of each
/// re-deriving the break points with their own float accumulation.
enum DFFlowLayoutMath {
    /// Groups `widths` into contiguous row ranges that each fit within `maxWidth` once `spacing`
    /// is added between items. A single item wider than `maxWidth` still gets its own row —
    /// it is never dropped.
    static func rowBreaks(widths: [CGFloat], maxWidth: CGFloat, spacing: CGFloat) -> [Range<Int>] {
        guard !widths.isEmpty else { return [] }
        var rows: [Range<Int>] = []
        var rowStart = 0
        var rowWidth = widths[0]
        for i in 1..<widths.count {
            let candidate = rowWidth + spacing + widths[i]
            if candidate > maxWidth {
                rows.append(rowStart..<i)
                rowStart = i
                rowWidth = widths[i]
            } else {
                rowWidth = candidate
            }
        }
        rows.append(rowStart..<widths.count)
        return rows
    }
}

/// Wraps chips onto multiple rows instead of scrolling off-screen, so every filter option stays
/// visible. Both methods measure every subview once up front and feed the identical array into
/// `DFFlowLayoutMath.rowBreaks`, so they always agree on where a row wraps.
private struct DFToggleGroupFlowLayout: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let maxWidth = proposal.width ?? .infinity
        let rows = DFFlowLayoutMath.rowBreaks(widths: sizes.map(\.width), maxWidth: maxWidth, spacing: spacing)

        var totalWidth: CGFloat = 0
        var totalHeight: CGFloat = 0
        for (rowIndex, row) in rows.enumerated() {
            let rowSizes = sizes[row]
            let rowWidth = rowSizes.map(\.width).reduce(0, +) + CGFloat(row.count - 1) * spacing
            let rowHeight = rowSizes.map(\.height).max() ?? 0
            totalWidth = max(totalWidth, rowWidth)
            totalHeight += rowHeight + (rowIndex > 0 ? spacing : 0)
        }
        return CGSize(width: totalWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let maxWidth = proposal.width ?? bounds.width
        let rows = DFFlowLayoutMath.rowBreaks(widths: sizes.map(\.width), maxWidth: maxWidth, spacing: spacing)

        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = sizes[row].map(\.height).max() ?? 0
            for i in row {
                subviews[i].place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(sizes[i]))
                x += sizes[i].width + spacing
            }
            y += rowHeight + spacing
        }
    }
}
