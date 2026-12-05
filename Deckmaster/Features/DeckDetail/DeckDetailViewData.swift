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
        /// Can't be played in the deck's format.
        let isNotLegal: Bool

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
    /// The section each card is stored under, which sorts it until its details arrive.
    let storedSections: [String: CardCategory]
    /// In list order, with what the catalog knows of each card.
    let entries: [DeckEntry]
    /// For exporting to PTCGL: set code and number for every card the catalog knows.
    let exportList: DeckList
    let validation: DeckValidation
    let cardCount: Int
    /// Copies the collection doesn't cover.
    let missingCount: Int
    /// Legal reprints whose text decides whether a rotated Trainer or Energy
    /// still plays, so their details can be downloaded.
    let reprintsNeedingDetails: [String]

    /// `sameName` holds the other printings of the deck's cards, for
    /// Trainers and Energy that stay legal through a reprint.
    init(
        cards: [DeckCard],
        catalog: [CatalogCard],
        sameName: [CatalogCard] = [],
        sets: [CatalogSet],
        owned: [OwnedCard],
        format: GameFormat,
        now: Date
    ) {
        let catalogByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let releaseDates = sets.reduce(into: [String: Date]()) { $0[$1.setID] = $1.releaseDate }
        let reprints = LegalReprints(catalog: sameName, sets: sets)
        let ordered = cards.sorted { $0.position < $1.position }
        let entries = ordered.map { card in
            let catalogCard = catalogByID[card.cardID]
            return card.entry(catalogCard: catalogCard, setReleaseDate: catalogCard.flatMap { releaseDates[$0.setID] }, now: now, reprints: reprints)
        }
        reprintsNeedingDetails = Array(Set(ordered.compactMap { catalogByID[$0.cardID] }.flatMap { card in
            card.reprintsNeedingDetails(in: format, setReleaseDate: releaseDates[card.setID], now: now, reprints: reprints)
        })).sorted()
        let missing = MissingCards(
            deck: entries,
            owned: owned.map { OwnedCopies(cardID: $0.cardID, functionalKey: $0.functionalKey.map(FunctionalKey.init(rawValue:)), quantity: $0.quantity) }
        )

        let validation = DeckValidator.validate(entries, format: format)
        var cellsByCategory: [CardCategory?: [Cell]] = [:]
        for (card, entry) in zip(ordered, entries) {
            let cell = Cell(
                id: entry.cardID,
                name: entry.name,
                count: entry.count,
                owned: missing[entry.cardID]?.owned ?? .zero,
                imageBaseURL: catalogByID[entry.cardID]?.imageBaseURL,
                isNotLegal: validation.notLegalCardIDs.contains(entry.cardID)
            )
            // The list's section sorts a card until its details arrive.
            cellsByCategory[entry.category ?? card.section, default: []].append(cell)
        }
        let order: [CardCategory?] = CardCategory.allCases + [nil]
        sections = order.compactMap { category in
            cellsByCategory[category].map { Section(category: category, cells: $0) }
        }
        self.entries = entries
        storedSections = ordered.reduce(into: [:]) { sections, card in
            if let section = card.section { sections[card.cardID] = section }
        }
        exportList = DeckList(exporting: cards, catalog: catalog, sets: sets, now: now)
        self.validation = validation
        cardCount = entries.reduce(0) { $0 + $1.count }
        missingCount = missing.missingCount
    }
}
