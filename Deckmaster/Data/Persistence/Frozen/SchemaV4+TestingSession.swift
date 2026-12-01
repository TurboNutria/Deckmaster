import Foundation
import SwiftData

extension SchemaV4 {
    /// Frozen: the testing session as V4 to V6 stored it, for migrating to V7.
    /// Never edit; the live model is `SchemaV7.TestingSession`.
    @Model nonisolated final class TestingSession {
        #Index<TestingSession>([\.uuid], [\.date], [\.isFinished], [\.deckID])

        var uuid: UUID = UUID()
        var name: String = ""
        var date: Date = Date.now
        var notes: String = ""
        var isFinished: Bool = false
        var createdAt: Date = Date.now

        var deckID: UUID?
        var deckName: String = ""

        @Relationship(deleteRule: .cascade, inverse: \Match.testingSession)
        var matches: [Match]? = []

        init(name: String, date: Date) {
            self.name = name
            self.date = date
        }
    }
}
