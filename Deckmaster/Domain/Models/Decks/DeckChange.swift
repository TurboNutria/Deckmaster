/// A card whose count differs between two versions of a deck.
nonisolated struct DeckChange: Hashable, Sendable {
    let name: String
    let category: CardCategory?
    let oldCount: Int
    let newCount: Int

    enum Kind: Hashable, Sendable {
        case added
        case removed
        /// In both versions, with a different count.
        case changed
    }

    /// Positive when copies were added.
    var delta: Int {
        newCount - oldCount
    }

    var kind: Kind {
        if oldCount == 0 { return .added }
        if newCount == 0 { return .removed }
        return .changed
    }
}
