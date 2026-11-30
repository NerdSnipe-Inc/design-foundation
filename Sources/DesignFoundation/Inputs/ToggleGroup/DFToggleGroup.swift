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
            }
        }
    }
}

/// Wraps chips onto multiple rows instead of scrolling off-screen, so every filter option stays
/// visible. Modeled on `DFCappedWidth` in `DFPopupSupport.swift`.
private struct DFToggleGroupFlowLayout: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let maxWidth = proposal.width ?? .infinity
        var rowWidth: CGFloat = 0
        var totalWidth: CGFloat = 0
        var totalHeight: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth > 0, rowWidth + spacing + size.width > maxWidth {
                totalHeight += rowHeight + spacing
                totalWidth = max(totalWidth, rowWidth)
                rowWidth = 0
                rowHeight = 0
            }
            rowWidth += (rowWidth > 0 ? spacing : 0) + size.width
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        totalWidth = max(totalWidth, rowWidth)
        return CGSize(width: totalWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let maxWidth = bounds.width
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x - bounds.minX + size.width > maxWidth {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
