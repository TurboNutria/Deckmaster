#if os(macOS)
import SwiftUI

/// Recent opponents as chips, and Search for any other archetype.
struct QuickLogOpponentSection: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        static let searchSymbol = "magnifyingglass"
    }

    let format: GameFormat
    let recent: [ArchetypeChoice]
    @Binding var selection: ArchetypeChoice?

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(.logMatchOpponentLabel)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            FlowLayout(spacing: Constants.spacing) {
                ForEach(chips) { choice in
                    QuickLogChip(title: choice.name, isSelected: choice == selection) {
                        selection = choice == selection ? nil : choice
                    }
                }
                NavigationLink {
                    ArchetypePickerView(
                        title: .logMatchOpponentLabel,
                        format: format,
                        selectedID: selection?.id,
                        showsRecent: true,
                        viewModel: ArchetypePickerViewModel(dependencies: dependencies)
                    ) { selection = $0 }
                } label: {
                    Label(.quickLogSearchOpponentButton, systemImage: Constants.searchSymbol)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
            }
        }
    }

    /// The one picked from Search shows too, so it can be seen and cleared.
    private var chips: [ArchetypeChoice] {
        guard let selection, !recent.contains(selection) else { return recent }
        return [selection] + recent
    }
}
#endif
