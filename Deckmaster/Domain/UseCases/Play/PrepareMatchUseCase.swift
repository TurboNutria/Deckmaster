import Foundation

/// How a new match starts: a win, now, on the given deck or else the last
/// one played. A tournament round takes the next round number; its deck
/// comes from the tournament when saved.
struct PrepareMatchUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(deckID: UUID?, tournamentID: UUID?, now: Date) throws -> MatchDraft {
        var draft = MatchDraft(date: now, result: .win)
        if let tournamentID {
            draft.tournamentID = tournamentID
            draft.round = TournamentRules.nextRound(after: try play.roundNumbers(tournamentID: tournamentID))
        } else {
            draft.deckID = try deckID ?? play.lastPlayedDeckID()
        }
        return draft
    }
}
