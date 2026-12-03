import SwiftUI

/// A row of capsules above the deck grid: All, each archetype in use, Archived.
struct DeckFilterChips: View {
    struct Option: Identifiable {
        let filter: DecksFilter
        let title: String

        var id: DecksFilter { filter }
    }

    private enum Constants {
        static let spacing: CGFloat = 8
    }

    let options: [Option]
    @Binding var selection: DecksFilter

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Constants.spacing) {
                ForEach(options) { option in
                    let isSelected = option.filter == selection
                    Button(option.title) { selection = option.filter }
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .tint(isSelected ? AnyShapeStyle(.themeHighlight) : AnyShapeStyle(.secondary))
                        .fontWeight(isSelected ? .semibold : .regular)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}
