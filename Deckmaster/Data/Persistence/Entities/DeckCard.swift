import Foundation
import SwiftData

extension SchemaV2 {
    /// Copies of one printing in a deck version.
    ///
    /// Name, section and functional key are copied from the catalog, so the
    /// list, the missing-card count and the watch work without it.
    @Model nonisolated final class DeckCard {
        #Index<DeckCard>([\.cardID], [\.functionalKey])

        var cardID: String = ""
        var name: String = ""
        /// Nil until the card's details are downloaded.
        var functionalKey: String?
        /// A `CardCategory`. Nil until the card's details are downloaded.
        var sectionRaw: String?
        var count: Int = 0
        /// Position in the list as imported or edited.
        var position: Int = 0
        var version: DeckVersion?

        init(cardID: String, name: String, count: Int, position: Int) {
            self.cardID = cardID
            self.name = name
            self.count = count
            self.position = position
        }

        var section: CardCategory? {
            get { sectionRaw.flatMap(CardCategory.init(rawValue:)) }
            set { sectionRaw = newValue?.rawValue }
        }
    }
}
