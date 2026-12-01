import Foundation
import SwiftData

extension SchemaV5 {
    /// A well-placed list from a recent Limitless tournament, read during the
    /// weekly archetype refresh. Lives in the local catalog store and is
    /// replaced on every refresh that reads something.
    @Model nonisolated final class CachedDeckList {
        #Index<CachedDeckList>([\.listID], [\.archetypeID, \.formatRaw])

        /// "\(tournamentID)/\(placing)": unique within a refresh.
        var listID: String = ""
        /// A `CachedArchetype.archetypeID`.
        var archetypeID: String = ""
        var formatRaw: String = GameFormat.standard.rawValue
        var tournamentID: String = ""
        var tournamentName: String = ""
        var tournamentDate: Date = Date.now
        var playerCount: Int?
        var placing: Int = 0
        var wins: Int = 0
        var losses: Int = 0
        var ties: Int = 0
        /// In the PTCGL export format, so the importer reads it like a pasted list.
        var listText: String = ""
        var cardCount: Int = 0
        var updatedAt: Date = Date.now

        init(draft: CommunityDeckListDraft, updatedAt: Date) {
            listID = "\(draft.tournamentID)/\(draft.placing)"
            archetypeID = draft.archetypeID
            formatRaw = draft.format.rawValue
            tournamentID = draft.tournamentID
            tournamentName = draft.tournamentName
            tournamentDate = draft.tournamentDate
            playerCount = draft.playerCount
            placing = draft.placing
            wins = draft.record.wins
            losses = draft.record.losses
            ties = draft.record.ties
            listText = PTCGLCodec.encode(draft.list)
            cardCount = draft.list.cardCount
            self.updatedAt = updatedAt
        }

        var format: GameFormat {
            GameFormat(rawValue: formatRaw) ?? .standard
        }

        var record: WinLossRecord {
            WinLossRecord(wins: wins, losses: losses, ties: ties)
        }
    }
}
