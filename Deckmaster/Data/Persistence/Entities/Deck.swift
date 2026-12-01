import Foundation
import SwiftData

extension SchemaV7 {
    /// A deck the trainer builds and plays. Its lists live in versions.
    @Model nonisolated final class Deck {
        #Index<Deck>([\.uuid], [\.isArchived], [\.lastPlayedAt])

        /// Stable across devices, for App Intents, the watch and backups.
        var uuid: UUID = UUID()
        var name: String = ""
        var formatRaw: String = GameFormat.standard.rawValue
        /// A `CustomArchetype.archetypeID` or a `CachedArchetype.archetypeID`.
        var archetypeID: String?
        var heroCardID: String?
        /// Whose art is blurred behind the deck; nil uses the hero card.
        var backgroundCardID: String?
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        /// Orders the sidebar. Set when a match is logged.
        var lastPlayedAt: Date?
        /// Hidden from the sidebar and the deck list; stats are kept.
        var isArchived: Bool = false
        /// Shown in the sidebar under Decks.
        var isFavorite: Bool = false

        @Relationship(deleteRule: .cascade, inverse: \DeckVersion.deck)
        var versions: [DeckVersion]? = []

        init(name: String, format: GameFormat) {
            self.name = name
            self.formatRaw = format.rawValue
        }

        var format: GameFormat {
            get { GameFormat(rawValue: formatRaw) ?? .standard }
            set { formatRaw = newValue.rawValue }
        }

        /// The highest number. iCloud may bring two with the same one; either is fine to show.
        var currentVersion: DeckVersion? {
            versions?.max { $0.number < $1.number }
        }
    }
}
