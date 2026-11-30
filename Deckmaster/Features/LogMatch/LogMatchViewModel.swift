import Foundation
import Observation

/// The Log match sheet, for a new match or an existing one. Only the result
/// is needed; games, once entered, set it.
@Observable
final class LogMatchViewModel {
    nonisolated enum Constants {
        /// Best of three.
        static let maxGames = 3
    }

    var draft: MatchDraft
    private(set) var saveError: LocalizedStringResource?
    /// Nil for a new match.
    let matchID: UUID?

    private let logMatch: LogMatchUseCase

    init(draft: MatchDraft, matchID: UUID? = nil, logMatch: LogMatchUseCase) {
        self.draft = draft
        self.matchID = matchID
        self.logMatch = logMatch
    }

    /// A new match. When the defaults can't be read, it starts plain rather than failing.
    static func new(
        dependencies: AppDependencies,
        deckID: UUID? = nil,
        tournamentID: UUID? = nil,
        testingSessionID: UUID? = nil,
        now: Date = .now
    ) -> LogMatchViewModel {
        let prepare = PrepareMatchUseCase(play: dependencies.play)
        let draft = (try? prepare.execute(deckID: deckID, tournamentID: tournamentID, testingSessionID: testingSessionID, now: now))
            ?? MatchDraft(date: now, result: .win, deckID: deckID, tournamentID: tournamentID, testingSessionID: testingSessionID)
        return LogMatchViewModel(draft: draft, logMatch: LogMatchUseCase(play: dependencies.play))
    }

    static func edit(_ match: Match, dependencies: AppDependencies) -> LogMatchViewModel {
        LogMatchViewModel(draft: match.draft, matchID: match.uuid, logMatch: LogMatchUseCase(play: dependencies.play))
    }

    var isRound: Bool { draft.tournamentID != nil }
    var isTesting: Bool { draft.testingSessionID != nil }
    var resultFromGames: MatchResult? { MatchResultRule.result(from: draft.games) }
    var gamesScore: WinLossRecord { WinLossRecord(draft.games.map(\.result)) }
    var canAddGame: Bool { draft.games.count < Constants.maxGames }

    /// What the result control shows: the games' verdict when there are games.
    var result: MatchResult {
        get { resultFromGames ?? draft.result }
        set { draft.result = newValue }
    }

    /// The loser of a game usually chooses to go first in the next, so a new
    /// game guesses from the last result. The first game isn't guessed.
    func addGame() {
        guard canAddGame else { return }
        let wentFirst: Bool? = switch draft.games.last?.result {
        case .loss?: true
        case .win?: false
        case .tie?, nil: nil
        }
        draft.games.append(GameRecord(.win, wentFirst: wentFirst))
    }

    func removeGames(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) where draft.games.indices.contains(index) {
            draft.games.remove(at: index)
        }
    }

    func chooseOpponent(_ choice: ArchetypeChoice?) {
        draft.opponentArchetypeID = choice?.id
        draft.opponentArchetypeName = choice?.name
    }

    func chooseDeck(_ deckID: UUID?) {
        guard deckID != draft.deckID else { return }
        draft.deckID = deckID
        draft.versionNumber = nil
    }

    /// False when saving failed; the error shows and the sheet stays.
    func save() -> Bool {
        do {
            try logMatch.execute(draft, matchID: matchID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
