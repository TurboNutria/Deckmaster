@testable import Deckmaster

nonisolated final class FakeCatalogIndexer: CatalogIndexing {
    enum Behaviour: Sendable {
        case succeed(sets: Int)
        case fail(any Error)
        /// Never finishes on its own, like a slow download.
        case waitForCancellation
    }

    let behaviour: LockedBox<Behaviour>
    let runs = LockedBox(0)

    init(_ behaviour: Behaviour) {
        self.behaviour = LockedBox(behaviour)
    }

    func indexCatalog(onProgress: @escaping @Sendable (CatalogIndexProgress) async -> Void) async throws {
        runs.update { $0 += 1 }
        switch behaviour.value {
        case .succeed(let sets):
            for completed in 0...sets {
                await onProgress(CatalogIndexProgress(completedSets: completed, totalSets: sets))
            }
        case .fail(let error):
            throw error
        case .waitForCancellation:
            try await Task.sleep(for: .seconds(60))
        }
    }
}
