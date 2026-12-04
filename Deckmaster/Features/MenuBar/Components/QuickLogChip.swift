#if os(macOS)
import SwiftUI

/// An opponent to pick with one click; clicking it again clears it.
struct QuickLogChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        if isSelected {
            Button(title, action: action)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .accessibilityAddTraits(.isSelected)
        } else {
            Button(title, action: action)
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
        }
    }
}
#endif
