import Foundation

extension CatalogCard {
    /// TCGdex's verdict, overruled by the ban list.
    nonisolated var isExpandedLegalAfterBans: Bool? {
        isBanned(in: .expanded) ? false : isExpandedLegal
    }

    nonisolated func isBanned(in format: GameFormat) -> Bool {
        BanList.isBanned(name: name, category: category, setID: setID, number: localID, in: format)
    }

    nonisolated var traits: CardTraits {
        CardTraits.of(cardID: cardID, name: name, category: category, rarity: rarity, stage: stage, energyType: energyType)
    }

    /// This printing's verdict, or a legal reprint's for a Trainer or Energy
    /// that rotated out. A ban always wins, and a reprint never makes a card
    /// less legal than its own verdict.
    nonisolated func legality(in format: GameFormat, setReleaseDate: Date?, now: Date, reprints: LegalReprints) -> CardLegality {
        let isLegal = switch format {
        case .standard: isStandardLegal
        case .expanded: isExpandedLegalAfterBans
        }
        let own = CardLegality.resolve(isLegal: isLegal, regulationMark: regulationMark, setReleaseDate: setReleaseDate, now: now)
        guard own != .legal,
              category == .trainer || category == .energy,
              !isBanned(in: format),
              let throughReprint = reprints.legality(of: cardID, normalizedName: normalizedName, effect: effect, in: format)
        else { return own }
        return throughReprint == .legal ? .legal : .notConfirmed
    }

    /// With traits and legality for validating a deck. The category stays nil
    /// until the card has details, so the validator knows which rules it can't
    /// check yet. `name` and `fallbackKey` replace the catalog's when given.
    nonisolated func deckEntry(
        count: Int,
        setReleaseDate: Date?,
        now: Date,
        reprints: LegalReprints = .none,
        name: String? = nil,
        fallbackKey: FunctionalKey? = nil
    ) -> DeckEntry {
        DeckEntry(
            cardID: cardID,
            name: name ?? self.name,
            count: count,
            category: category,
            functionalKey: functionalKey.map(FunctionalKey.init(rawValue:)) ?? fallbackKey,
            traits: traits,
            standardLegality: legality(in: .standard, setReleaseDate: setReleaseDate, now: now, reprints: reprints),
            expandedLegality: legality(in: .expanded, setReleaseDate: setReleaseDate, now: now, reprints: reprints)
        )
    }

    /// Legal reprints of this card whose text is needed to tell whether it
    /// plays in `format`. Empty when the card is legal on its own.
    nonisolated func reprintsNeedingDetails(in format: GameFormat, setReleaseDate: Date?, now: Date, reprints: LegalReprints) -> [String] {
        guard category == .trainer || category == .energy,
              legality(in: format, setReleaseDate: setReleaseDate, now: now, reprints: .none) != .legal
        else { return [] }
        return reprints.printingsWithoutText(of: cardID, normalizedName: normalizedName, in: format)
    }
}
