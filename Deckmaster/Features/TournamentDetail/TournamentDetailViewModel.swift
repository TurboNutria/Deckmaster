import Foundation
import Observation

@Observable
final class TournamentDetailViewModel {
    let tournamentID: UUID
    private(set) var actionError: LocalizedStringResource?

    private let finishTournament: FinishTournamentUseCase
    private let deleteTournament: DeleteTournamentUseCase

    init(tournamentID: UUID, finishTournament: FinishTournamentUseCase, deleteTournament: DeleteTournamentUseCase) {
        self.tournamentID = tournamentID
        self.finishTournament = finishTournament
        self.deleteTournament = deleteTournament
    }

    convenience init(tournamentID: UUID, dependencies: AppDependencies) {
        self.init(
            tournamentID: tournamentID,
            finishTournament: FinishTournamentUseCase(play: dependencies.play),
            deleteTournament: DeleteTournamentUseCase(play: dependencies.play)
        )
    }

    /// False when the numbers can't be right or saving failed.
    func finish(placing: Int?, playerCount: Int?) -> Bool {
        guard TournamentRules.isPlacingPossible(placing, playerCount: playerCount) else { return false }
        return perform { try finishTournament.execute(tournamentID: tournamentID, placing: placing, playerCount: playerCount) }
    }

    func delete() -> Bool {
        perform { try deleteTournament.execute(tournamentID: tournamentID) }
    }

    private func perform(_ action: () throws -> Void) -> Bool {
        do {
            try action()
            actionError = nil
            return true
        } catch {
            actionError = userMessage(for: error)
            return false
        }
    }
}
