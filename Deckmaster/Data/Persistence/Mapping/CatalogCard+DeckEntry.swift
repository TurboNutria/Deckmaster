import Foundation

extension CatalogCard {
    nonisolated var traits: CardTraits {
        CardTraits.of(cardID: cardID, name: name, category: category, rarity: rarity, stage: stage, energyType: energyType)
    }

    /// With traits and legality for validating a deck. The category stays nil
    /// until the card has details, so the validator knows which rules it can't
    /// check yet. `name` and `fallbackKey` replace the catalog's when given.
    nonisolated func deckEntry(
        count: Int,
        setReleaseDate: Date?,
        now: Date,
        name: String? = nil,
        fallbackKey: FunctionalKey? = nil
    ) -> DeckEntry {
        let legality = { (isLegal: Bool?) in
            CardLegality.resolve(isLegal: isLegal, regulationMark: self.regulationMark, setReleaseDate: setReleaseDate, now: now)
        }
        return DeckEntry(
            cardID: cardID,
            name: name ?? self.name,
            count: count,
            category: category,
            functionalKey: functionalKey.map(FunctionalKey.init(rawValue:)) ?? fallbackKey,
            traits: traits,
            standardLegality: legality(isStandardLegal),
            expandedLegality: legality(isExpandedLegal)
        )
    }
}
