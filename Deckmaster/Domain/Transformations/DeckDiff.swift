/// What changed between two versions of a deck, card by card.
///
/// Reprints are the same card: swapping one printing for another with the
/// same functional key is not a change. Cards without details are compared
/// by printing.
nonisolated enum DeckDiff {
    static func changes(from old: [DeckEntry], to new: [DeckEntry]) -> [DeckChange] {
        let oldTally = tally(old)
        let newTally = tally(new)

        let changes = Set(oldTally.keys).union(newTally.keys).compactMap { identity -> DeckChange? in
            let before = oldTally[identity]
            let after = newTally[identity]
            let oldCount = before?.count ?? 0
            let newCount = after?.count ?? 0
            guard oldCount != newCount, let sample = after ?? before else { return nil }
            return DeckChange(name: sample.name, category: sample.category, oldCount: oldCount, newCount: newCount)
        }
        return changes.sorted(by: listOrder)
    }

    private struct Tally {
        var name: String
        var category: CardCategory?
        var count: Int
    }

    private static func tally(_ entries: [DeckEntry]) -> [String: Tally] {
        entries.reduce(into: [:]) { result, entry in
            let identity = entry.functionalKey?.rawValue ?? entry.cardID
            result[identity, default: Tally(name: entry.name, category: entry.category, count: 0)].count += entry.count
        }
    }

    /// Pokémon, Trainer, Energy as in the list, then cards without details; by name within each.
    private static func listOrder(_ lhs: DeckChange, _ rhs: DeckChange) -> Bool {
        let order = CardCategory.allCases
        let left = lhs.category.flatMap { order.firstIndex(of: $0) } ?? order.count
        let right = rhs.category.flatMap { order.firstIndex(of: $0) } ?? order.count
        return left != right ? left < right : lhs.name < rhs.name
    }
}
