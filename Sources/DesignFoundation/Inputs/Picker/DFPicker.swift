// Not part of the watchOS core-subset release: .menu (the default style) and .segmented
// are both unavailable on watchOS, so DFPicker can't even be constructed there.
#if !os(watchOS)

import SwiftUI

public struct DFPicker<SelectionValue: Hashable & Sendable, Content: View>: View {
    private let label: String
    @Binding private var selection: SelectionValue
    private let content: Content

    @Environment(\.dfTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dfPickerStyle) private var style

    public init(
        _ label: String,
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.label = label
        self._selection = selection
        self.content = content()
    }

    public var body: some View {
        let config = DFPickerStyleConfiguration(
            label: label,
            content: AnyView(
                Picker(label, selection: $selection) {
                    content
                }
            ),
            isDisabled: !isEnabled,
            theme: theme
        )
        style.makeBody(configuration: config)
            .accessibilityLabel(label)
    }
}

/// `.tag(_:)` returns `some View`, an opaque type the `DFPicker` extension below can't name as a
/// generic constraint — this concrete wrapper is what makes `Content == ForEach<[String], String, _>`
/// nameable at all. Implementation plumbing for the `options:` initializer below, not meant to be
/// constructed directly — `public` only because it appears in that initializer's generic signature.
public struct DFPickerOptionRow: View {
    let option: String

    public var body: some View {
        Text(option).tag(option)
    }
}

public extension DFPicker where SelectionValue == String, Content == ForEach<[String], String, DFPickerOptionRow> {
    /// Convenience over a flat list of string options — no dedup, same `ForEach(options, id: \.self)`
    /// identity behavior you'd get hand-writing it. For custom rows, use the `content:` initializer.
    init(_ label: String, selection: Binding<String>, options: [String]) {
        self.init(label, selection: selection) {
            ForEach(options, id: \.self) { option in
                DFPickerOptionRow(option: option)
            }
        }
    }
}

#endif
