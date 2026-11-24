@testable import Deckmaster

nonisolated final class FakeCardDetailsLoader: CardDetailsLoading {
    let requests = LockedBox<[[String]]>([])
    let error = LockedBox<(any Error)?>(nil)

    func loadDetails(for cardIDs: [String]) async throws {
        requests.update { $0.append(cardIDs) }
        if let error = error.value { throw error }
    }
}
