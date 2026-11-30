import Foundation
import SwiftData

extension SchemaV4 {
    /// An event played with one deck version. Its record comes from its rounds;
    /// it isn't stored.
    @Model nonisolated final class Tournament {
        #Index<Tournament>([\.uuid], [\.date], [\.isFinished])

        /// Stable across devices, for App Intents, the watch and backups.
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
        /// Set by Finish. Placing can stay empty on a finished tournament,
        /// so it can't tell whether one is still in progress.
        var isFinished: Bool = false
        var createdAt: Date = Date.now

        var version: DeckVersion?
        /// Copied with the deck's name, as on `Match`.
        var deckID: UUID?
        var deckName: String = ""

        @Relationship(deleteRule: .cascade, inverse: \Match.tournament)
        var matches: [Match]? = []

        init(name: String, date: Date, category: TournamentCategory) {
            self.name = name
            self.date = date
            self.categoryRaw = category.rawValue
        }

        var category: TournamentCategory {
            get { TournamentCategory(rawValue: categoryRaw) ?? .leagueChallenge }
            set { categoryRaw = newValue.rawValue }
        }

        var record: WinLossRecord {
            WinLossRecord((matches ?? []).map(\.result))
        }
    }
}
