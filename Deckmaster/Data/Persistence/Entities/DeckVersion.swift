import Foundation
import SwiftData

extension SchemaV7 {
    /// One list of a deck. A list that has been played is never rewritten:
    /// see `VersioningPolicy`.
    @Model nonisolated final class DeckVersion {
        var number: Int = 1
        var createdAt: Date = Date.now
        var deck: Deck?

        @Relationship(deleteRule: .cascade, inverse: \DeckCard.version)
        var cards: [DeckCard]? = []

        /// Deleting the deck keeps its matches, which still show its copied name.
        @Relationship(deleteRule: .nullify, inverse: \Match.version)
        var matches: [Match]? = []

        @Relationship(deleteRule: .nullify, inverse: \Tournament.version)
        var tournaments: [Tournament]? = []

        init(number: Int) {
            self.number = number
        }

        var matchCount: Int {
            matches?.count ?? 0
        }

        /// In list order; SwiftData doesn't keep the order of a relationship.
        var sortedCards: [DeckCard] {
            (cards ?? []).sorted { $0.position < $1.position }
        }
    }
}
