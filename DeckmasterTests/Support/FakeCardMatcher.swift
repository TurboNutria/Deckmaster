import DeckmasterDomain
@testable import Deckmaster

/// Answers each match with the next queued result.
nonisolated final class FakeCardMatcher: CardMatching {
    let results = LockedBox<[ScanMatch?]>([])

    func match(_ clues: PrintedCardClues) async throws -> ScanMatch? {
        var next: ScanMatch?
        results.update { next = $0.isEmpty ? nil : $0.removeFirst() }
        return next
    }
}
