import Foundation

/// Writes matches and tournaments. Screens read them with `@Query`.
/// Both are addressed by `uuid`, which is stable across devices.
protocol PlayRepository {
    /// A tournament round plays the tournament's deck version, whatever the draft says.
    @discardableResult
    func logMatch(_ draft: MatchDraft) throws -> UUID
    func updateMatch(_ draft: MatchDraft, matchID: UUID) throws
    func deleteMatch(matchID: UUID) throws

    @discardableResult
    func createTournament(_ draft: TournamentDraft) throws -> UUID
    /// Changing the deck moves every round to it, so the tournament plays one list.
    func updateTournament(_ draft: TournamentDraft, tournamentID: UUID) throws
    func finishTournament(tournamentID: UUID, placing: Int?, playerCount: Int?) throws
    /// Deletes its rounds too.
    func deleteTournament(tournamentID: UUID) throws

    /// The round numbers logged so far, to pick the next one.
    func roundNumbers(tournamentID: UUID) throws -> [Int?]
    /// The deck of the most recent match, for a new match's default.
    func lastPlayedDeckID() throws -> UUID?
}
