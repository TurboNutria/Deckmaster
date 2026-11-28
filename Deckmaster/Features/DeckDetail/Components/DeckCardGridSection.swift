import SwiftUI

/// "Pokémon · 20" over the section's cards, in list order.
struct DeckCardGridSection: View {
    private enum Constants {
        static let cellWidth: CGFloat = 100
        static let headerSpacing: CGFloat = 8
        static let headerPadding: CGFloat = 16
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
    }

    let section: DeckDetailViewData.Section
    let titleStyle: Color

    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(title)
                .font(.headline)
                .foregroundStyle(titleStyle)
                .padding(.horizontal, Constants.headerPadding)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing) {
                ForEach(section.cells) { cell in
                    NavigationLink(value: Route.card(id: cell.id)) {
                        DeckCardCell(cell: cell)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var title: LocalizedStringResource {
        switch section.category {
        case .pokemon: .deckDetailPokemonHeader(section.cardCount)
        case .trainer: .deckDetailTrainerHeader(section.cardCount)
        case .energy: .deckDetailEnergyHeader(section.cardCount)
        case nil: .deckDetailOtherHeader(section.cardCount)
        }
    }
}
