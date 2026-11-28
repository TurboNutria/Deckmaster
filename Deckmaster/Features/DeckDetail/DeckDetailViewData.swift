import Foundation

/// What the deck page shows, built from the current version's cards, the
/// catalog and the collection.
struct DeckDetailViewData {
    struct Cell: Identifiable, Equatable {
        let id: String
        let name: String
        let count: Int
        /// Copies the collection covers, reprints included.
        let owned: Int
        let imageBaseURL: URL?

        var isComplete: Bool {
            owned >= count
        }
    }

    struct Section: Identifiable, Equatable {
        /// Nil for cards whose category is still unknown.
        let category: CardCategory?
        let cells: [Cell]

        var id: String {
            category?.rawValue ?? ""
        }

        var cardCount: Int {
            cells.reduce(0) { $0 + $1.count }
        }
    }

    let sections: [Section]
    let validation: DeckValidation
    let cardCount: Int
    /// Copies the collection doesn't cover.
    let missingCount: Int

    init(cards: [DeckCard], catalog: [CatalogCard], sets: [CatalogSet], owned: [OwnedCard], format: GameFormat, now: Date) {
        let catalogByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let releaseDates = sets.reduce(into: [String: Date]()) { $0[$1.setID] = $1.releaseDate }
        let ordered = cards.sorted { $0.position < $1.position }
        let entries = ordered.map { card in
            let catalogCard = catalogByID[card.cardID]
            return card.entry(catalogCard: catalogCard, setReleaseDate: catalogCard.flatMap { releaseDates[$0.setID] }, now: now)
        }
        let missing = MissingCards(
            deck: entries,
            owned: owned.map { OwnedCopies(cardID: $0.cardID, functionalKey: $0.functionalKey.map(FunctionalKey.init(rawValue:)), quantity: $0.quantity) }
        )

        var cellsByCategory: [CardCategory?: [Cell]] = [:]
        for (card, entry) in zip(ordered, entries) {
            let cell = Cell(
                id: entry.cardID,
                name: entry.name,
                count: entry.count,
                owned: missing[entry.cardID]?.owned ?? .zero,
                imageBaseURL: catalogByID[entry.cardID]?.imageBaseURL
            )
            // The list's section sorts a card until its details arrive.
            cellsByCategory[entry.category ?? card.section, default: []].append(cell)
        }
        let order: [CardCategory?] = CardCategory.allCases + [nil]
        sections = order.compactMap { category in
            cellsByCategory[category].map { Section(category: category, cells: $0) }
        }
        validation = DeckValidator.validate(entries, format: format)
        cardCount = entries.reduce(0) { $0 + $1.count }
        missingCount = missing.missingCount
    }
}
