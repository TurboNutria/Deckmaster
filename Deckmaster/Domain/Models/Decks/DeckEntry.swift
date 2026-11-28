/// A printing in a deck and how many copies of it, with what the rules,
/// the missing-card count and the version diff need to know.
nonisolated struct DeckEntry: Hashable, Sendable {
    let cardID: String
    let name: String
    let count: Int
    /// Nil until the card's details are downloaded.
    let category: CardCategory?
    let functionalKey: FunctionalKey?
    let traits: CardTraits
    let standardLegality: CardLegality
    let expandedLegality: CardLegality

    init(
        cardID: String,
        name: String,
        count: Int,
        category: CardCategory? = nil,
        functionalKey: FunctionalKey? = nil,
        traits: CardTraits = [],
        standardLegality: CardLegality = .notConfirmed,
        expandedLegality: CardLegality = .notConfirmed
    ) {
        self.cardID = cardID
        self.name = name
        self.count = count
        self.category = category
        self.functionalKey = functionalKey
        self.traits = traits
        self.standardLegality = standardLegality
        self.expandedLegality = expandedLegality
    }

    var hasDetails: Bool {
        category != nil
    }

    func legality(in format: GameFormat) -> CardLegality {
        switch format {
        case .standard: standardLegality
        case .expanded: expandedLegality
        }
    }
}
