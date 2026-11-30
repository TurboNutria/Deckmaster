import Foundation
import SwiftData

extension SchemaV3 {
    /// Frozen: the tournament as M3 stored it, for migrating to V4. Never edit;
    /// the live model is `SchemaV4.Tournament`.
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

        init(name: String) {
            self.name = name
        }
    }
}
