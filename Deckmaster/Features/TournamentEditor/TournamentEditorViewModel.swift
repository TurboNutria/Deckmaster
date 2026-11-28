import Foundation
import Observation

/// New or edited tournament. A new one dated before today starts finished.
@Observable
final class TournamentEditorViewModel {
    var draft: TournamentDraft
    private(set) var saveError: LocalizedStringResource?
    /// Nil for a new tournament.
    let tournamentID: UUID?

    private let saveTournament: SaveTournamentUseCase
    private let now: () -> Date

    init(draft: TournamentDraft, tournamentID: UUID? = nil, saveTournament: SaveTournamentUseCase, now: @escaping () -> Date = { .now }) {
        self.draft = draft
        self.tournamentID = tournamentID
        self.saveTournament = saveTournament
        self.now = now
    }

    static func new(dependencies: AppDependencies, now: @escaping () -> Date = { .now }) -> TournamentEditorViewModel {
        let draft = TournamentDraft(
            name: "",
            date: now(),
            category: .leagueChallenge,
            deckID: try? dependencies.play.lastPlayedDeckID()
        )
        return TournamentEditorViewModel(draft: draft, saveTournament: SaveTournamentUseCase(play: dependencies.play), now: now)
    }

    static func edit(_ tournament: Tournament, dependencies: AppDependencies) -> TournamentEditorViewModel {
        TournamentEditorViewModel(draft: tournament.draft, tournamentID: tournament.uuid, saveTournament: SaveTournamentUseCase(play: dependencies.play))
    }

    var isNew: Bool { tournamentID == nil }

    var date: Date {
        get { draft.date }
        set {
            draft.date = newValue
            if isNew { draft.isFinished = TournamentRules.startsFinished(on: newValue, now: now()) }
        }
    }

    var isPlacingPossible: Bool {
        TournamentRules.isPlacingPossible(draft.placing, playerCount: draft.playerCount)
    }

    func chooseDeck(_ deckID: UUID?) {
        guard deckID != draft.deckID else { return }
        draft.deckID = deckID
        draft.versionNumber = nil
    }

    /// False when it couldn't be saved; the error shows and the sheet stays.
    func save() -> Bool {
        guard isPlacingPossible else { return false }
        do {
            try saveTournament.execute(draft, fallbackName: String(localized: draft.category.title), tournamentID: tournamentID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
