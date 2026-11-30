// Not part of the watchOS core-subset release: .menu (the default style) and .segmented
// are both unavailable on watchOS, so DFPicker can't even be constructed there.
#if !os(watchOS)

import SwiftUI

// MARK: - Configuration

/// Passed to every DFPickerStyle.makeBody.
/// Not Sendable: holds AnyView.
public struct DFPickerStyleConfiguration {
    public let label: String
    /// The native SwiftUI Picker, configured with selection + content but without .pickerStyle().
    /// Styles call `.pickerStyle(...)` on this to set the variant.
    public let content: AnyView
    public let isDisabled: Bool
    public let theme: DFTheme

    public init(label: String, content: AnyView, isDisabled: Bool, theme: DFTheme) {
        self.label = label
        self.content = content
        self.isDisabled = isDisabled
        self.theme = theme
    }
}

// MARK: - Protocol

public protocol DFPickerStyle {
    associatedtype Body: View
    @ViewBuilder func makeBody(configuration: DFPickerStyleConfiguration) -> Body
}

// MARK: - Type Erasure

public struct AnyDFPickerStyle: DFPickerStyle, @unchecked Sendable {
    private let _makeBody: (DFPickerStyleConfiguration) -> AnyView

    public init<S: DFPickerStyle & Sendable>(_ style: S) {
        _makeBody = { AnyView(style.makeBody(configuration: $0)) }
    }

    public func makeBody(configuration: DFPickerStyleConfiguration) -> some View {
        _makeBody(configuration)
    }
}

// MARK: - Environment

private struct DFPickerStyleKey: EnvironmentKey {
    static let defaultValue: AnyDFPickerStyle = AnyDFPickerStyle(DFMenuPickerStyle())
}

public extension EnvironmentValues {
    var dfPickerStyle: AnyDFPickerStyle {
        get { self[DFPickerStyleKey.self] }
        set { self[DFPickerStyleKey.self] = newValue }
    }
}

public extension View {
    func dfPickerStyle<S: DFPickerStyle & Sendable>(_ style: S) -> some View {
        environment(\.dfPickerStyle, AnyDFPickerStyle(style))
    }
}

// MARK: - Convenience static vars

public extension DFPickerStyle where Self == DFSegmentedPickerStyle {
    static var segmented: DFSegmentedPickerStyle { DFSegmentedPickerStyle() }
}
public extension DFPickerStyle where Self == DFMenuPickerStyle {
    static var menu: DFMenuPickerStyle { DFMenuPickerStyle() }
}
public extension DFPickerStyle where Self == DFWheelPickerStyle {
    static var wheel: DFWheelPickerStyle { DFWheelPickerStyle() }
}

// MARK: - Built-in: Segmented

public struct DFSegmentedPickerStyle: DFPickerStyle, Sendable {
    public init() {}

    public func makeBody(configuration: DFPickerStyleConfiguration) -> some View {
        configuration.content
            .pickerStyle(.segmented)
            .disabled(configuration.isDisabled)
            .opacity(configuration.isDisabled ? 0.5 : 1.0)
    }
}

// MARK: - Built-in: Menu (default)

public struct DFMenuPickerStyle: DFPickerStyle, Sendable {
    public init() {}

    public func makeBody(configuration: DFPickerStyleConfiguration) -> some View {
        configuration.content
            .pickerStyle(.menu)
            .tint(configuration.theme.colors.primary)
            .disabled(configuration.isDisabled)
            .opacity(configuration.isDisabled ? 0.5 : 1.0)
    }
}

// MARK: - Built-in: Wheel

public struct DFWheelPickerStyle: DFPickerStyle, Sendable {
    public init() {}

    public func makeBody(configuration: DFPickerStyleConfiguration) -> some View {
#if os(iOS) || os(watchOS)
        configuration.content
            .pickerStyle(.wheel)
            .disabled(configuration.isDisabled)
            .opacity(configuration.isDisabled ? 0.5 : 1.0)
#else
        configuration.content
            .pickerStyle(.menu)
            .disabled(configuration.isDisabled)
            .opacity(configuration.isDisabled ? 0.5 : 1.0)
#endif
    }
}

// MARK: - Convenience static var for glass

@available(iOS 26, macOS 26, watchOS 26, *)
public extension DFPickerStyle where Self == DFGlassPickerStyle {
    static var glass: DFGlassPickerStyle { DFGlassPickerStyle() }
}

// MARK: - Built-in: Glass (iOS/macOS 26+)

@available(iOS 26, macOS 26, watchOS 26, *)
public struct DFGlassPickerStyle: DFPickerStyle, Sendable {
    public init() {}

    public func makeBody(configuration: DFPickerStyleConfiguration) -> some View {
        let theme = configuration.theme
        let useGlass = theme.materials.preferLiquidGlass
        let background: AnyShapeStyle = useGlass
            ? AnyShapeStyle(theme.materials.surfaceMaterial)
            : AnyShapeStyle(theme.colors.surface)
        configuration.content
            .pickerStyle(.menu)
            .tint(useGlass ? Color.white : theme.colors.primary)
            .disabled(configuration.isDisabled)
            .padding(.horizontal, theme.spacing.md)
            .padding(.vertical, theme.spacing.sm)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: theme.radius.md))
            .overlay {
                if useGlass {
                    RoundedRectangle(cornerRadius: theme.radius.md)
                        .stroke(.white.opacity(0.2), lineWidth: 0.5)
                }
            }
            .opacity(configuration.isDisabled ? 0.5 : 1.0)
    }
}

#endif
