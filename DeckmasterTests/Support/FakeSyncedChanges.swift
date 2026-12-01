@testable import Deckmaster

/// Sends a set number of changes, then ends, so a watch returns.
struct FakeSyncedChanges: SyncedChangesObserving {
    var count = 1

    func changes() -> AsyncStream<Void> {
        AsyncStream { continuation in
            for _ in 0..<count {
                continuation.yield()
            }
            continuation.finish()
        }
    }
}
