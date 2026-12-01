/// A deck card with what the suggestion rules read from its details.
nonisolated struct SuggestionCard: Hashable, Sendable {
    let name: String
    let count: Int
    /// Nil until the card's details are downloaded.
    let category: CardCategory?
    let traits: CardTraits
    /// TCGdex's stage: "Basic", "Stage1", "Stage2".
    let stage: String?
    let evolvesFrom: String?

    init(
        name: String,
        count: Int,
        category: CardCategory? = nil,
        traits: CardTraits = [],
        stage: String? = nil,
        evolvesFrom: String? = nil
    ) {
        self.name = name
        self.count = count
        self.category = category
        self.traits = traits
        self.stage = stage
        self.evolvesFrom = evolvesFrom
    }
}
