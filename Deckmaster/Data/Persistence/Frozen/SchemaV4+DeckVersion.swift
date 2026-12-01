import Foundation
import SwiftData

extension SchemaV4 {
    /// Frozen: the version as V4 to V6 stored it, for migrating to V7. Never edit;
    /// the live model is `SchemaV7.DeckVersion`.
    @Model nonisolated final class DeckVersion {
        var number: Int = 1
        var createdAt: Date = Date.now
        var deck: Deck?

        @Relationship(deleteRule: .cascade, inverse: \DeckCard.version)
        var cards: [DeckCard]? = []

        @Relationship(deleteRule: .nullify, inverse: \Match.version)
        var matches: [Match]? = []

        @Relationship(deleteRule: .nullify, inverse: \Tournament.version)
        var tournaments: [Tournament]? = []

        init(number: Int) {
            self.number = number
        }
    }
}
