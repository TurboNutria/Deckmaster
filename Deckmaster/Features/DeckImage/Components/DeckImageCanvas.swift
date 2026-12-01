import SwiftUI

/// The deck as an image: its hero card and name, then every card by section
/// with its count, all in colour (the list is shared, not the collection).
/// Laid out without lazy stacks, which leave off-screen rows out of a render.
struct DeckImageCanvas: View {
    private enum Constants {
        static let padding: CGFloat = 20
        static let spacing: CGFloat = 18
        static let sectionSpacing: CGFloat = 8
        static let columns = 6
        static let gridSpacing: CGFloat = 6
        static let footerOpacity = 0.6
        static let brand = "Deckmaster"
    }

    let content: DeckImageContent
    let images: [URL: UIImage]
    let includesRecord: Bool

    var body: some View {
        let theme = CardTheme(hue: content.hue)
        VStack(alignment: .leading, spacing: Constants.spacing) {
            DeckImageHeader(content: content, heroImage: image(for: content.heroImageBaseURL), includesRecord: includesRecord, theme: theme)
            ForEach(content.sections) { section in
                VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                    Text(title(of: section))
                        .font(.headline)
                        .foregroundStyle(theme.secondaryText)
                    // Fixed tile widths: a grid would hand a short last row's spare width around.
                    VStack(alignment: .leading, spacing: Constants.gridSpacing) {
                        ForEach(rows(of: section.cards), id: \.first?.id) { row in
                            HStack(alignment: .top, spacing: Constants.gridSpacing) {
                                ForEach(row) { card in
                                    DeckImageCardTile(card: card, image: image(for: card.imageBaseURL))
                                        .frame(width: tileWidth)
                                }
                            }
                        }
                    }
                }
            }
            Text(verbatim: Constants.brand)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary.opacity(Constants.footerOpacity))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(Constants.padding)
        .foregroundStyle(.primary)
        .background(theme.background)
    }

    private var tileWidth: CGFloat {
        let columns = CGFloat(Constants.columns)
        return (DeckImageRenderer.Constants.width - Constants.padding * 2 - Constants.gridSpacing * (columns - 1)) / columns
    }

    private func image(for url: URL?) -> UIImage? {
        url.flatMap { images[$0] }
    }

    private func rows(of cards: [DeckImageContent.Card]) -> [[DeckImageContent.Card]] {
        stride(from: 0, to: cards.count, by: Constants.columns).map {
            Array(cards[$0..<min($0 + Constants.columns, cards.count)])
        }
    }

    private func title(of section: DeckImageContent.Section) -> LocalizedStringResource {
        switch section.category {
        case .pokemon: .deckDetailPokemonHeader(section.cardCount)
        case .trainer: .deckDetailTrainerHeader(section.cardCount)
        case .energy: .deckDetailEnergyHeader(section.cardCount)
        case nil: .deckDetailOtherHeader(section.cardCount)
        }
    }
}
