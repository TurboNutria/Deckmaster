import SwiftUI

/// "Drakloak" over why, with "Add 4" (or "Swap", when it also cuts) when
/// there is something to apply.
struct DeckSuggestionRow: View {
    private enum Constants {
        static let spacing: CGFloat = 12
    }

    let suggestion: DeckSuggestion
    let isApplying: Bool
    let onApply: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Constants.spacing))
            : AnyLayout(HStackLayout(spacing: Constants.spacing))
        layout {
            VStack(alignment: .leading) {
                Text(suggestion.title)
                Text(suggestion.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: .zero) }
            if let applyTitle = suggestion.applyTitle {
                Button(applyTitle, action: onApply)
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .disabled(isApplying)
            }
        }
    }
}
