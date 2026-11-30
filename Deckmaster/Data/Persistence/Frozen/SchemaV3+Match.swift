import Foundation
import SwiftData

extension SchemaV3 {
    /// Frozen: the match as M3 stored it, for migrating to V4. Never edit;
    /// the live model is `SchemaV4.Match`.
    @Model nonisolated final class Match {
        #Index<Match>([\.uuid], [\.date], [\.opponentArchetypeID], [\.deckID])

        var uuid: UUID = UUID()
        var date: Date = Date.now
        var resultRaw: String = MatchResult.win.rawValue
        var games: [GameRecord] = []
        var opponentArchetypeID: String?
        var opponentArchetypeName: String?
        var notes: String = ""
        var createdAt: Date = Date.now

        var version: DeckVersion?
        var deckID: UUID?
        var deckName: String = ""

        var tournament: Tournament?
        var round: Int?

        init(date: Date, result: MatchResult) {
            self.date = date
            self.resultRaw = result.rawValue
        }
    }
}
