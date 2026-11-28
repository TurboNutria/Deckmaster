import Foundation

/// What stats need from a match, without SwiftData, so they can be computed
/// and tested as plain values (and later on the watch).
nonisolated struct MatchSummary: Hashable, Sendable, Identifiable {
    let id: UUID
    let date: Date
    let result: MatchResult
    let games: [GameRecord]
    /// A Limitless or custom archetype id; nil when the rival wasn't noted.
    let opponentArchetypeID: String?
    /// Copied when the match was logged, so it survives renames and a missing cache.
    let opponentArchetypeName: String?
    /// Nil once the deck was deleted.
    let versionNumber: Int?
    /// Not a tournament round.
    let isCasual: Bool

    init(
        id: UUID = UUID(),
        date: Date,
        result: MatchResult,
        games: [GameRecord] = [],
        opponentArchetypeID: String? = nil,
        opponentArchetypeName: String? = nil,
        versionNumber: Int? = nil,
        isCasual: Bool = true
    ) {
        self.id = id
        self.date = date
        self.result = result
        self.games = games
        self.opponentArchetypeID = opponentArchetypeID
        self.opponentArchetypeName = opponentArchetypeName
        self.versionNumber = versionNumber
        self.isCasual = isCasual
    }
}
