import DeckmasterDomain
import Foundation
import Observation

@Observable
final class CardDetailViewModel {
    /// Pokémon need details to compare attacks; this caps how many printings are fetched.
    static let maxPrintingsToLoad = 40

    let cardID: String
    private(set) var detailsState: LoadState = .idle
    private(set) var actionError: LocalizedStringResource?

    private let collection: any CollectionRepository
    private let cardDetails: any CardDetailsLoading

    init(cardID: String, collection: any CollectionRepository, cardDetails: any CardDetailsLoading) {
        self.cardID = cardID
        self.collection = collection
        self.cardDetails = cardDetails
    }

    convenience init(cardID: String, dependencies: AppDependencies) {
        self.init(cardID: cardID, collection: dependencies.collection, cardDetails: dependencies.cardDetails)
    }

    func loadDetails() async {
        detailsState = .loading
        do {
            try await cardDetails.loadDetails(for: [cardID])
            detailsState = .loaded
        } catch {
            detailsState = Task.isCancelled ? .idle : .failed(userMessage(for: error))
        }
    }

    /// Best effort: other printings are secondary, so failures are not shown.
    func loadPrintings(_ cardIDs: [String]) async {
        try? await cardDetails.loadDetails(for: Array(cardIDs.prefix(Self.maxPrintingsToLoad)))
    }

    func setQuantity(_ quantity: Int, variant: CardVariant, of card: CollectibleCard) {
        perform { try collection.setQuantity(quantity, of: card, variant: variant) }
    }

    func setFeatured(_ isFeatured: Bool) {
        perform { try collection.setFeatured(isFeatured, cardID: cardID) }
    }

    private func perform(_ write: () throws -> Void) {
        do {
            try write()
            actionError = nil
        } catch {
            actionError = userMessage(for: error)
        }
    }
}
