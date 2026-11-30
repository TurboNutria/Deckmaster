import SwiftUI

/// Generic types cannot hold static stored properties.
private enum GlassNavigationRowConstants {
    static let chevronSymbol = "chevron.right"
}

/// A `GlassSection` row that opens a route, with the chevron a List row shows.
struct GlassNavigationRow<Content: View>: View {
    let value: Route
    @ViewBuilder let content: Content

    var body: some View {
        NavigationLink(value: value) {
            HStack {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: GlassNavigationRowConstants.chevronSymbol)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
