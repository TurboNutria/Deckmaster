/// A card whose count differs between two versions of a deck.
nonisolated struct DeckChange: Hashable, Sendable {
    let name: String
    let category: CardCategory?
    let oldCount: Int
    let newCount: Int

    /// Positive when copies were added.
    var delta: Int {
        newCount - oldCount
    }
}
