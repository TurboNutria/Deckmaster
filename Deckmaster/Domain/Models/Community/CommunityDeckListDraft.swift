import Foundation

/// A player's list from a finished Limitless tournament, before it is cached.
nonisolated struct CommunityDeckListDraft: Hashable, Sendable {
    let archetypeID: String
    let format: GameFormat
    let tournamentID: String
    let tournamentName: String
    let tournamentDate: Date
    let playerCount: Int?
    let placing: Int
    let record: WinLossRecord
    let list: DeckList
}
