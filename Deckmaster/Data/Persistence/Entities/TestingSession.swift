import Foundation
import SwiftData

extension SchemaV7 {
    /// Casual matches played to try a deck out, often across several of its
    /// versions. Each match keeps its own version, so the record by version
    /// comes from grouping them; nothing else is stored.
    @Model nonisolated final class TestingSession {
        #Index<TestingSession>([\.uuid], [\.date], [\.isFinished], [\.deckID])

        /// Stable across devices, for App Intents, the watch and backups.
        var uuid: UUID = UUID()
        var name: String = ""
        var date: Date = Date.now
        var notes: String = ""
        var isFinished: Bool = false
        var createdAt: Date = Date.now

        /// Copied with the deck's name, as on `Tournament`, so the session
        /// survives the deck.
        var deckID: UUID?
        var deckName: String = ""

        @Relationship(deleteRule: .cascade, inverse: \Match.testingSession)
        var matches: [Match]? = []

        init(name: String, date: Date) {
            self.name = name
            self.date = date
        }

        var record: WinLossRecord {
            WinLossRecord((matches ?? []).map(\.result))
        }
    }
}
