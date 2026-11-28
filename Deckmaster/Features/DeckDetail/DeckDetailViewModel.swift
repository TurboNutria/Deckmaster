import Foundation
import Observation

/// The deck page reads the deck with `@Query`; this downloads the card
/// details its rules need. Editing arrives with the next step.
@Observable
final class DeckDetailViewModel {
    let deckID: UUID

    private let loadCardDetails: LoadCardDetailsUseCase

    init(deckID: UUID, loadCardDetails: LoadCardDetailsUseCase) {
        self.deckID = deckID
        self.loadCardDetails = loadCardDetails
    }

    convenience init(deckID: UUID, dependencies: AppDependencies) {
        self.init(deckID: deckID, loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails))
    }

    /// Best effort: offline, the page shows what it has and says which rules
    /// it couldn't check. The loader skips details that are still fresh.
    func loadDetails(for cardIDs: [String]) async {
        guard !cardIDs.isEmpty else { return }
        try? await loadCardDetails.execute(cardIDs: cardIDs)
    }
}
