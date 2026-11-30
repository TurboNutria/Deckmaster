import Foundation
import SwiftData

extension SchemaV4 {
    /// One match: casual, a tournament round or part of a testing session.
    /// Matches are their own records, never counters on the deck, so the
    /// watch can add them without conflicts.
    @Model nonisolated final class Match {
        #Index<Match>([\.uuid], [\.date], [\.opponentArchetypeID], [\.deckID])

        /// Stable across devices, for App Intents, the watch and backups.
        var uuid: UUID = UUID()
        var date: Date = Date.now
        var resultRaw: String = MatchResult.win.rawValue
        var games: [GameRecord] = []
        var opponentArchetypeID: String?
        /// Copied, so the match reads right after a rename or without the archetype cache.
        var opponentArchetypeName: String?
        var notes: String = ""
        var createdAt: Date = Date.now

        var version: DeckVersion?
        /// Copied with the deck's name, so the match survives the deck and
        /// can be filtered by deck without walking the version.
        var deckID: UUID?
        var deckName: String = ""

        var tournament: Tournament?
        var round: Int?

        var testingSession: TestingSession?

        init(date: Date, result: MatchResult) {
            self.date = date
            self.resultRaw = result.rawValue
        }

        var result: MatchResult {
            get { MatchResult(rawValue: resultRaw) ?? .win }
            set { resultRaw = newValue.rawValue }
        }
    }
}
