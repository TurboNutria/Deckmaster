import Foundation

extension DeckCard {
    /// What is copied into the deck itself: enough to compare versions.
    nonisolated var listEntry: DeckEntry {
        DeckEntry(cardID: cardID, name: name, count: count, category: section, functionalKey: storedKey)
    }

    /// With traits and legality from the catalog, for validating the deck.
    nonisolated func entry(catalogCard: CatalogCard?, setReleaseDate: Date?, now: Date, reprints: LegalReprints = .none) -> DeckEntry {
        guard let catalogCard else {
            return DeckEntry(
                cardID: cardID, name: name, count: count,
                functionalKey: storedKey,
                traits: CardTraits.of(cardID: cardID, name: name, category: nil)
            )
        }
        return catalogCard.deckEntry(count: count, setReleaseDate: setReleaseDate, now: now, reprints: reprints, name: name, fallbackKey: storedKey)
    }

    private nonisolated var storedKey: FunctionalKey? {
        functionalKey.map(FunctionalKey.init(rawValue:))
    }
}
