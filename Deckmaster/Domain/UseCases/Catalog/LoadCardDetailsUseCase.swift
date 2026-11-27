/// Downloads the details of cards in the index: variants, legality, attacks.
struct LoadCardDetailsUseCase {
    private let cardDetails: any CardDetailsLoading

    init(cardDetails: any CardDetailsLoading) {
        self.cardDetails = cardDetails
    }

    func execute(cardIDs: [String]) async throws {
        try await cardDetails.loadDetails(for: cardIDs)
    }
}
