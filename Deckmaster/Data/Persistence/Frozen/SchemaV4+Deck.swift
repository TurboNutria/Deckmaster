import Foundation
import SwiftData

extension SchemaV4 {
    /// Frozen: the deck as V4 to V6 stored it, for migrating to V7. Never edit;
    /// the live model is `SchemaV7.Deck`.
    @Model nonisolated final class Deck {
        #Index<Deck>([\.uuid], [\.isArchived], [\.lastPlayedAt])

        var uuid: UUID = UUID()
        var name: String = ""
        var formatRaw: String = GameFormat.standard.rawValue
        var archetypeID: String?
        var heroCardID: String?
        var backgroundCardID: String?
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        var lastPlayedAt: Date?
        var isArchived: Bool = false

        @Relationship(deleteRule: .cascade, inverse: \DeckVersion.deck)
        var versions: [DeckVersion]? = []

        init(name: String, format: GameFormat) {
            self.name = name
            self.formatRaw = format.rawValue
        }
    }
}
