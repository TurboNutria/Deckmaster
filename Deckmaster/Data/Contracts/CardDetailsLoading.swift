nonisolated protocol CardDetailsLoading: Sendable {
    func loadDetails(for cardIDs: [String]) async throws
}

extension CardDetailsLoader: CardDetailsLoading {}
