import Foundation
import SwiftData

extension SchemaV2 {
    /// Frozen: the version as M2 stored it, for migrating to V3. Never edit;
    /// the live model is `SchemaV3.DeckVersion`.
    @Model nonisolated final class DeckVersion {
        var number: Int = 1
        var createdAt: Date = Date.now
        var deck: Deck?

        @Relationship(deleteRule: .cascade, inverse: \DeckCard.version)
        var cards: [DeckCard]? = []

        init(number: Int) {
            self.number = number
        }
    }
}
