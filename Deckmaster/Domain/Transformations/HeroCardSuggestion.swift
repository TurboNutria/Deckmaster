/// The card a new deck shows until someone picks one: the main attacker,
/// usually the Pokémon with a rule box ("Dragapult ex" over "Dreepy").
nonisolated enum HeroCardSuggestion {
    /// Normalized endings of rule-box Pokémon: ex, EX, GX, V, VMAX, VSTAR.
    private static let ruleBoxSuffixes = [" ex", "-ex", " gx", " v", " vmax", " vstar"]

    /// Among the Pokémon, a rule box first, then the most copies, then list order.
    static func pick(from entries: [DeckEntry]) -> String? {
        let pokemon = entries.enumerated().filter { $0.element.category == .pokemon }
        let best = pokemon.min { lhs, rhs in
            let (left, right) = (hasRuleBox(lhs.element), hasRuleBox(rhs.element))
            if left != right { return left }
            if lhs.element.count != rhs.element.count { return lhs.element.count > rhs.element.count }
            return lhs.offset < rhs.offset
        }
        return best?.element.cardID
    }

    private static func hasRuleBox(_ entry: DeckEntry) -> Bool {
        let name = NameNormalizer.normalize(entry.name)
        return ruleBoxSuffixes.contains { name.hasSuffix($0) }
    }
}
