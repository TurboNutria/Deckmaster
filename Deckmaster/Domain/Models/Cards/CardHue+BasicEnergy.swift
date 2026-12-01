extension CardHue {
    /// The types of a set made only of basic Energy ("Grass Energy",
    /// "Basic Fire Energy"), in card order and once each. Nil when any card is
    /// something else, or there are no cards.
    nonisolated static func basicEnergyTypes(inCardsNamed names: [String]) -> [CardHue]? {
        guard !names.isEmpty else { return nil }
        var types: [CardHue] = []
        for name in names {
            guard let match = name.wholeMatch(of: /(?:Basic )?(\w+) Energy/),
                  let type = CardHue(energyType: String(match.1)) else { return nil }
            if !types.contains(type) { types.append(type) }
        }
        return types
    }
}
