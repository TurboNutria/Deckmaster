import Foundation

/// Saves a match from the menu bar as one game, with who went first when
/// noted. A tournament round takes the next number; a testing match plays
/// the session's deck on its usual version.
struct QuickLogMatchUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    /// Returns the new match's id.
    @discardableResult
    func execute(_ entry: QuickLogEntry, now: Date) throws -> UUID {
        let prepare = PrepareMatchUseCase(play: play)
        var draft = switch entry.destination {
        case .testing(let session):
            try prepare.execute(deckID: nil, tournamentID: nil, testingSessionID: session.id, now: now)
        case .tournament(let tournament):
            try prepare.execute(deckID: nil, tournamentID: tournament.id, now: now)
        case .casual:
            try prepare.execute(deckID: entry.deckID, tournamentID: nil, now: now)
        }
        draft.result = entry.result
        draft.games = [GameRecord(entry.result, wentFirst: entry.wentFirst)]
        draft.opponentArchetypeID = entry.opponent?.id
        draft.opponentArchetypeName = entry.opponent?.name
        return try LogMatchUseCase(play: play).execute(draft)
    }
}
