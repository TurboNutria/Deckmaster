import Foundation

extension LegalReprints {
    /// From catalog printings, usually the ones sharing a name with the cards
    /// on screen. Pokémon are left out: their reprints also need the same
    /// attacks and abilities.
    nonisolated init(catalog: [CatalogCard], sets: [CatalogSet]) {
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        self.init(printings: catalog.compactMap { card in
            guard card.category != .pokemon else { return nil }
            let formats = Set(GameFormat.allCases.filter { card.isLegalPrinting(in: $0, set: setsByID[card.setID]) })
            guard !formats.isEmpty else { return nil }
            return Printing(cardID: card.cardID, normalizedName: card.normalizedName, effect: card.effect, formats: formats)
        })
    }
}

private extension CatalogCard {
    /// The card's own verdict once its details are in, its set's before that.
    nonisolated func isLegalPrinting(in format: GameFormat, set: CatalogSet?) -> Bool {
        guard !isBanned(in: format) else { return false }
        guard detailsFetchedAt != nil else { return set?.isLegal(in: format) ?? false }
        switch format {
        case .standard: return isStandardLegal == true
        case .expanded: return isExpandedLegal == true
        }
    }
}
