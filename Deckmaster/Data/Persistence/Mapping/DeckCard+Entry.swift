import Foundation

extension DeckCard {
    /// What is copied into the deck itself: enough to compare versions.
    nonisolated var listEntry: DeckEntry {
        DeckEntry(cardID: cardID, name: name, count: count, category: section, functionalKey: functionalKey.map(FunctionalKey.init(rawValue:)))
    }

    /// With traits and legality from the catalog, for validating the deck.
    /// The category stays nil until the catalog card has details, so the
    /// validator knows which rules it can't check yet.
    nonisolated func entry(catalogCard: CatalogCard?, setReleaseDate: Date?, now: Date) -> DeckEntry {
        guard let catalogCard else {
            return DeckEntry(
                cardID: cardID, name: name, count: count,
                functionalKey: functionalKey.map(FunctionalKey.init(rawValue:)),
                traits: CardTraits.of(cardID: cardID, name: name, category: nil)
            )
        }
        let legality = { (isLegal: Bool?) in
            CardLegality.resolve(isLegal: isLegal, regulationMark: catalogCard.regulationMark, setReleaseDate: setReleaseDate, now: now)
        }
        return DeckEntry(
            cardID: cardID,
            name: name,
            count: count,
            category: catalogCard.category,
            functionalKey: catalogCard.functionalKey.map(FunctionalKey.init(rawValue:)) ?? functionalKey.map(FunctionalKey.init(rawValue:)),
            traits: catalogCard.traits,
            standardLegality: legality(catalogCard.isStandardLegal),
            expandedLegality: legality(catalogCard.isExpandedLegal)
        )
    }
}

extension CatalogCard {
    nonisolated var traits: CardTraits {
        CardTraits.of(cardID: cardID, name: name, category: category, rarity: rarity, stage: stage, energyType: energyType)
    }
}
