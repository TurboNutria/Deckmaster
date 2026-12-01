import Foundation

/// What Siri says after logging a match, and what undoing it needs.
nonisolated struct LoggedMatch: Hashable, Sendable {
    let matchID: UUID
    let result: MatchResult
    /// With the match counted.
    let deck: DeckSnapshot
    /// Set when the match went in as a tournament round.
    let tournament: TournamentReference?
    let round: Int?
}
