/// Checks a deck against the construction rules of the Pokémon TCG.
nonisolated enum DeckValidator {
    private enum Constants {
        static let deckSize = 60
        static let maxCopiesPerName = 4
        static let maxAceSpecs = 1
        static let maxRadiants = 1
        static let maxPrismStarCopiesPerName = 1
    }

    static func validate(_ entries: [DeckEntry], format: GameFormat) -> DeckValidation {
        var issues: [DeckIssue] = []

        let total = copies(in: entries)
        if total != Constants.deckSize {
            issues.append(.cardCount(total))
        }

        // Same-named cards count together across printings and reprints.
        let byName = Dictionary(grouping: entries) { NameNormalizer.normalize($0.name) }
            .values
            .sorted { $0[0].name < $1[0].name }
        for group in byName where !group.contains(where: { $0.traits.contains(.basicEnergy) }) {
            let count = copies(in: group)
            if count > Constants.maxCopiesPerName {
                issues.append(.tooManyCopies(name: group[0].name, count: count))
            }
        }

        let aceSpecs = copies(in: entries.filter { $0.traits.contains(.aceSpec) })
        if aceSpecs > Constants.maxAceSpecs {
            issues.append(.tooManyAceSpecs(aceSpecs))
        }
        let radiants = copies(in: entries.filter { $0.traits.contains(.radiant) })
        if radiants > Constants.maxRadiants {
            issues.append(.tooManyRadiants(radiants))
        }
        for group in byName where group.contains(where: { $0.traits.contains(.prismStar) }) {
            let count = copies(in: group)
            if count > Constants.maxPrismStarCopiesPerName {
                issues.append(.tooManyPrismStarCopies(name: group[0].name, count: count))
            }
        }

        let hasCardsWithoutDetails = entries.contains { !$0.hasDetails }
        // Without every card's details, a missing Basic may only be unknown.
        if !hasCardsWithoutDetails, !entries.contains(where: { $0.traits.contains(.basicPokemon) }) {
            issues.append(.noBasicPokemon)
        }

        let notLegal = entries.filter { $0.legality(in: format) == .notLegal }
        if !notLegal.isEmpty {
            issues.append(.notLegal(copies: copies(in: notLegal), format: format))
        }

        return DeckValidation(
            issues: issues,
            notLegalCardIDs: Set(notLegal.map(\.cardID)),
            unconfirmedCardIDs: Set(entries.filter { $0.legality(in: format) == .notConfirmed }.map(\.cardID)),
            hasCardsWithoutDetails: hasCardsWithoutDetails
        )
    }

    private static func copies(in entries: [DeckEntry]) -> Int {
        entries.reduce(0) { $0 + $1.count }
    }
}
