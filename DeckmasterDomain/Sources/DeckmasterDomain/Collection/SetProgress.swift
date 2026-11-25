import Foundation

/// How much of a set is owned, counted like the printed "042/103": distinct
/// cards (any variant) numbered within the set's official count. Secret rares
/// above that number do not count, so 100% means the main set is complete.
public struct SetProgress: Hashable, Sendable {
    public let setID: String
    public let ownedCards: Int
    public let officialCards: Int
    public let lastAdded: Date

    public var fraction: Double {
        officialCards == 0 ? 0 : min(1, Double(ownedCards) / Double(officialCards))
    }

    public var isComplete: Bool {
        ownedCards >= officialCards
    }

    /// One owned row, reduced to what progress needs.
    public struct Entry: Sendable {
        public let cardID: String
        public let setID: String
        public let number: String
        public let addedAt: Date

        public init(cardID: String, setID: String, number: String, addedAt: Date) {
            self.cardID = cardID
            self.setID = setID
            self.number = number
            self.addedAt = addedAt
        }
    }

    /// Within the printed numbering. Promo numbers like "SWSH001" count by their digits.
    public static func isInMainSet(number: String, officialCount: Int) -> Bool {
        guard let value = CardNumber(number).value else { return false }
        return value >= 1 && value <= officialCount
    }

    /// Progress for every set with at least one owned card that is in the catalog.
    public static func compute(owned: [Entry], officialCounts: [String: Int]) -> [String: SetProgress] {
        var result: [String: SetProgress] = [:]
        for (setID, entries) in Dictionary(grouping: owned, by: \.setID) {
            guard let official = officialCounts[setID], let lastAdded = entries.map(\.addedAt).max() else { continue }
            let mainSet = Set(entries.filter { isInMainSet(number: $0.number, officialCount: official) }.map(\.cardID))
            result[setID] = SetProgress(setID: setID, ownedCards: mainSet.count, officialCards: official, lastAdded: lastAdded)
        }
        return result
    }

    /// Incomplete sets, most recently added to first.
    public static func inProgress(owned: [Entry], officialCounts: [String: Int], limit: Int) -> [SetProgress] {
        compute(owned: owned, officialCounts: officialCounts).values
            .filter { !$0.isComplete }
            .sorted { ($0.lastAdded, $1.setID) > ($1.lastAdded, $0.setID) }
            .prefix(limit)
            .map { $0 }
    }
}
