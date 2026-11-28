import Foundation
import Observation

@Observable
final class MatchDetailViewModel {
    let matchID: UUID
    private(set) var deleteError: LocalizedStringResource?

    private let deleteMatch: DeleteMatchUseCase

    init(matchID: UUID, deleteMatch: DeleteMatchUseCase) {
        self.matchID = matchID
        self.deleteMatch = deleteMatch
    }

    convenience init(matchID: UUID, dependencies: AppDependencies) {
        self.init(matchID: matchID, deleteMatch: DeleteMatchUseCase(play: dependencies.play))
    }

    /// False when it failed; the error shows on the page.
    func delete() -> Bool {
        do {
            try deleteMatch.execute(matchID: matchID)
            deleteError = nil
            return true
        } catch {
            deleteError = userMessage(for: error)
            return false
        }
    }
}
