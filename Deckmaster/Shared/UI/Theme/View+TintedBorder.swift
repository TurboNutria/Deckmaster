import SwiftUI

nonisolated extension EnvironmentValues {
    /// The colour of grouped sections' borders. Card pages set their hue's
    /// accent; elsewhere it's nil and borders take the tint, the theme's main colour.
    @Entry var borderTint: Color?
}

extension View {
    /// A hairline in the theme's colour just inside a rounded shape's edge,
    /// so groups read as made rather than bare.
    func tintedBorder(_ shape: some InsettableShape) -> some View {
        modifier(TintedBorder(shape: shape))
    }

    /// Paints grouped sections' borders inside this view with `color`.
    func borderTint(_ color: Color) -> some View {
        environment(\.borderTint, color)
    }
}

/// Generic types cannot hold static stored properties.
private enum TintedBorderConstants {
    static let lineWidth: CGFloat = 1
    static let opacity: Double = 0.35
}

private struct TintedBorder<S: InsettableShape>: ViewModifier {
    let shape: S

    @Environment(\.borderTint) private var borderTint

    func body(content: Content) -> some View {
        content.overlay {
            shape.strokeBorder(style.opacity(TintedBorderConstants.opacity), lineWidth: TintedBorderConstants.lineWidth)
                .allowsHitTesting(false)
        }
    }

    private var style: AnyShapeStyle {
        borderTint.map(AnyShapeStyle.init) ?? AnyShapeStyle(.tint)
    }
}
