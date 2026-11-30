import Foundation

/// How a new match starts: a win, now, on the given deck or else the last
/// one played. A tournament round takes the next round number; its deck
/// comes from the tournament when saved. A testing match plays the
/// session's deck, on the version its last match used unless a newer list
/// was made since.
struct PrepareMatchUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(deckID: UUID?, tournamentID: UUID?, testingSessionID: UUID? = nil, now: Date) throws -> MatchDraft {
        var draft = MatchDraft(date: now, result: .win)
        if let tournamentID {
            draft.tournamentID = tournamentID
            draft.round = TournamentRules.nextRound(after: try play.roundNumbers(tournamentID: tournamentID))
        } else if let testingSessionID {
            let defaults = try play.testingSessionDefaults(sessionID: testingSessionID)
            draft.testingSessionID = testingSessionID
            draft.deckID = defaults.deckID
            draft.versionNumber = TestingStatsCalculator.defaultVersion(defaults)
        } else {
            draft.deckID = try deckID ?? play.lastPlayedDeckID()
        }
        return draft
    }
}
