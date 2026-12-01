import Foundation

nonisolated enum LogShortcutMatchError: Error, Equatable {
    /// No deck was given and none has been played yet, or it was deleted.
    case noDeck
}

/// Logs a match from Siri or Shortcuts: on the given deck or the last one
/// played, as the next round when the deck has a tournament in progress,
/// else as a casual match.
struct LogShortcutMatchUseCase {
    private let play: any PlayRepository
    private let shortcuts: any ShortcutsReading

    init(play: any PlayRepository, shortcuts: any ShortcutsReading) {
        self.play = play
        self.shortcuts = shortcuts
    }

    func execute(result: MatchResult, deckID: UUID?, opponent: ArchetypeChoice?, now: Date) throws -> LoggedMatch {
        guard let deckID = try deckID ?? play.lastPlayedDeckID(),
              try !shortcuts.decks(ids: [deckID]).isEmpty
        else { throw LogShortcutMatchError.noDeck }

        let tournament = try shortcuts.tournamentInProgress(deckID: deckID)
        var draft = try PrepareMatchUseCase(play: play).execute(deckID: deckID, tournamentID: tournament?.id, now: now)
        draft.result = result
        draft.opponentArchetypeID = opponent?.id
        draft.opponentArchetypeName = opponent?.name
        let matchID = try LogMatchUseCase(play: play).execute(draft)

        guard let deck = try shortcuts.decks(ids: [deckID]).first else { throw LogShortcutMatchError.noDeck }
        return LoggedMatch(matchID: matchID, result: result, deck: deck, tournament: tournament, round: draft.round)
    }
}
