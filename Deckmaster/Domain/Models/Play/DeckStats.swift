import Foundation

/// A deck's record and how it got there, for the Record section and the Stats screen.
nonisolated struct DeckStats: Hashable, Sendable {
    /// The win rate after each match, oldest first.
    nonisolated struct TrendPoint: Hashable, Sendable {
        let date: Date
        let winRate: Double
        let versionNumber: Int?
    }

    /// The deck's record against one opponent archetype.
    nonisolated struct Matchup: Hashable, Sendable, Identifiable {
        /// Nil groups the matches whose opponent wasn't noted.
        let archetypeID: String?
        /// The name copied on the most recent match against it.
        let name: String?
        let record: WinLossRecord
        /// Few matches make a percentage misleading, so the record shows alone until then.
        let showsWinRate: Bool

        var id: String {
            archetypeID ?? name ?? ""
        }
    }

    let record: WinLossRecord
    let trend: [TrendPoint]
    /// Games, not matches: who goes first changes from game to game.
    let goingFirst: WinLossRecord
    let goingSecond: WinLossRecord
    /// Most played first; unnoted opponents last.
    let matchups: [Matchup]
    /// Up to the last few results, oldest first.
    let recentResults: [MatchResult]
    let lastPlayedAt: Date?

    static let empty = DeckStats(
        record: WinLossRecord(),
        trend: [],
        goingFirst: WinLossRecord(),
        goingSecond: WinLossRecord(),
        matchups: [],
        recentResults: [],
        lastPlayedAt: nil
    )
}
