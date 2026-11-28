import Foundation

/// Saves a new or edited tournament. A blank name falls back to the
/// category's, and only a finished tournament keeps a placing.
struct SaveTournamentUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    /// Creates the tournament when `tournamentID` is nil. Returns its id.
    @discardableResult
    func execute(_ draft: TournamentDraft, fallbackName: String, tournamentID: UUID? = nil) throws -> UUID {
        var draft = draft
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.name = name.isEmpty ? fallbackName : name
        draft.notes = draft.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.placing = draft.isFinished ? TournamentRules.positive(draft.placing) : nil
        draft.playerCount = draft.isFinished ? TournamentRules.positive(draft.playerCount) : nil
        guard let tournamentID else { return try play.createTournament(draft) }
        try play.updateTournament(draft, tournamentID: tournamentID)
        return tournamentID
    }
}
