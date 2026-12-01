import Foundation
import SwiftData

extension SchemaV3 {
    /// Frozen: the deck card as M3 stored it, for migrating to V4. Never edit;
    /// the live model is `SchemaV4.DeckCard`.
    @Model nonisolated final class DeckCard {
        #Index<DeckCard>([\.cardID], [\.functionalKey])

        var cardID: String = ""
        var name: String = ""
        var functionalKey: String?
        var sectionRaw: String?
        var count: Int = 0
        var position: Int = 0
        var version: DeckVersion?

        init(cardID: String, name: String, count: Int, position: Int) {
            self.cardID = cardID
            self.name = name
            self.count = count
            self.position = position
        }
    }
}
