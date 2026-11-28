import Foundation
import SwiftData

extension SchemaV2 {
    /// One list of a deck. A list that has been played is never rewritten:
    /// see `VersioningPolicy`.
    @Model nonisolated final class DeckVersion {
        var number: Int = 1
        var createdAt: Date = Date.now
        var deck: Deck?

        @Relationship(deleteRule: .cascade, inverse: \DeckCard.version)
        var cards: [DeckCard]? = []

        init(number: Int) {
            self.number = number
        }

        /// Matches arrive with M3; until then no version has been played.
        var matchCount: Int {
            0
        }

        /// In list order; SwiftData doesn't keep the order of a relationship.
        var sortedCards: [DeckCard] {
            (cards ?? []).sorted { $0.position < $1.position }
        }
    }
}
