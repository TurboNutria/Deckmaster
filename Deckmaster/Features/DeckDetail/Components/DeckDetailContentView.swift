import SwiftData
import SwiftUI

/// The hero header over the backdrop's art, the deck rules, how much of it
/// the collection covers, and the cards by section.
struct DeckDetailContentView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 32
        static let horizontalPadding: CGFloat = 16
        static let topPadding: CGFloat = 32
        static let bottomPadding: CGFloat = 24
        static let maxContentWidth: CGFloat = 900
        static let emptySymbol = "rectangle.stack"
    }

    let deck: Deck
    let cards: [DeckCard]
    let viewModel: DeckDetailViewModel

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Query private var owned: [OwnedCard]
    @State private var headerGeometry = HeaderGeometry()

    init(deck: Deck, cards: [DeckCard], viewModel: DeckDetailViewModel) {
        self.deck = deck
        self.cards = cards
        self.viewModel = viewModel
        let cardIDs = cards.map(\.cardID) + [deck.heroCardID, deck.backdropCardID].compactMap(\.self)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        let data = DeckDetailViewData(cards: cards, catalog: catalog, sets: sets, owned: owned, format: deck.format, now: .now)
        let hero = card(deck.heroCardID)
        let theme = CardTheme(hue: hero?.hue ?? .colorless)
        ScrollView {
            GlassEffectContainer {
                VStack(spacing: Constants.sectionSpacing) {
                    DeckDetailHeaderView(deck: deck, hero: hero, cardCount: data.cardCount, theme: theme)
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                            headerGeometry.bottom = $0
                        }
                    if data.sections.isEmpty {
                        ContentUnavailableView(.deckDetailEmptyLabel, systemImage: Constants.emptySymbol)
                    } else {
                        GlassSection(title: Text(.deckDetailRulesHeader), titleStyle: theme.secondaryText) {
                            DeckValidationRows(validation: data.validation)
                        }
                        GlassSection(title: Text(.deckDetailCollectionHeader), titleStyle: theme.secondaryText) {
                            DeckCollectionRow(cardCount: data.cardCount, missingCount: data.missingCount)
                        }
                        ForEach(data.sections) { section in
                            DeckCardGridSection(section: section, titleStyle: theme.secondaryText)
                        }
                    }
                }
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.top, Constants.topPadding)
                .padding(.bottom, Constants.bottomPadding)
                .frame(maxWidth: Constants.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .background {
            CardArtBackdropView(imageBaseURL: card(deck.backdropCardID)?.imageBaseURL, theme: theme, headerGeometry: headerGeometry)
        }
        .navigationTitle(deck.name)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: cards.map(\.cardID)) {
            await viewModel.loadDetails(for: cards.map(\.cardID))
        }
    }

    private func card(_ cardID: String?) -> CatalogCard? {
        catalog.first { $0.cardID == cardID }
    }
}
