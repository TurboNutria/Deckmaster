import Foundation

/// How much of a set is owned: distinct printings, any variant, out of every
/// card listed in the set (secret rares included).
public struct SetProgress: Hashable, Sendable {
    public let setID: String
    public let ownedCards: Int
    public let totalCards: Int
    public let lastAdded: Date

    public var fraction: Double {
        totalCards == 0 ? 0 : min(1, Double(ownedCards) / Double(totalCards))
    }

    /// One owned row, reduced to what progress needs.
    public struct Entry: Sendable {
        public let cardID: String
        public let setID: String
        public let addedAt: Date

        public init(cardID: String, setID: String, addedAt: Date) {
            self.cardID = cardID
            self.setID = setID
            self.addedAt = addedAt
        }
    }

    /// Sets with at least one owned card and still incomplete, most recently added to first.
    public static func inProgress(owned: [Entry], totals: [String: Int], limit: Int) -> [SetProgress] {
        let bySet = Dictionary(grouping: owned, by: \.setID)
        let progress = bySet.compactMap { setID, entries -> SetProgress? in
            guard let total = totals[setID], let lastAdded = entries.map(\.addedAt).max() else { return nil }
            return SetProgress(setID: setID, ownedCards: Set(entries.map(\.cardID)).count, totalCards: total, lastAdded: lastAdded)
        }
        return progress
            .filter { $0.ownedCards < $0.totalCards }
            .sorted { ($0.lastAdded, $1.setID) > ($1.lastAdded, $0.setID) }
            .prefix(limit)
            .map { $0 }
    }
}
