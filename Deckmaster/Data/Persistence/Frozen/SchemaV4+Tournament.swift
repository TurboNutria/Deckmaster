import Foundation
import SwiftData

extension SchemaV4 {
    /// Frozen: the tournament as V4 to V6 stored it, for migrating to V7. Never edit;
    /// the live model is `SchemaV7.Tournament`.
    @Model nonisolated final class Tournament {
        #Index<Tournament>([\.uuid], [\.date], [\.isFinished])

        var uuid: UUID = UUID()
        var name: String = ""
        var date: Date = Date.now
        var categoryRaw: String = TournamentCategory.leagueChallenge.rawValue
        var venueName: String?
        var city: String?
        var latitude: Double?
        var longitude: Double?
        var playerCount: Int?
        var placing: Int?
        var notes: String = ""
        var isFinished: Bool = false
        var createdAt: Date = Date.now

        var version: DeckVersion?
        var deckID: UUID?
        var deckName: String = ""

        @Relationship(deleteRule: .cascade, inverse: \Match.tournament)
        var matches: [Match]? = []

        init(name: String, date: Date, category: TournamentCategory) {
            self.name = name
            self.date = date
            self.categoryRaw = category.rawValue
        }
    }
}
