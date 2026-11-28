import Foundation

/// Saves a new or edited match. Games, when entered, set the result,
/// and a tournament round without a number takes the next one.
struct LogMatchUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    /// Creates the match when `matchID` is nil. Returns its id.
    @discardableResult
    func execute(_ draft: MatchDraft, matchID: UUID? = nil) throws -> UUID {
        var draft = draft
        draft.result = MatchResultRule.result(from: draft.games) ?? draft.result
        draft.notes = draft.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if let tournamentID = draft.tournamentID, draft.round == nil {
            draft.round = TournamentRules.nextRound(after: try play.roundNumbers(tournamentID: tournamentID))
        }
        guard let matchID else { return try play.logMatch(draft) }
        try play.updateMatch(draft, matchID: matchID)
        return matchID
    }
}
