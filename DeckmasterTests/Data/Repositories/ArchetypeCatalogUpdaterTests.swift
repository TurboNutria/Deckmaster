import Foundation
import Testing
@testable import Deckmaster

struct ArchetypeCatalogUpdaterTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let clock = LockedBox(Date(timeIntervalSince1970: 1_800_000_000))

    @Test func aCompleteRefreshIsRemembered() async {
        let updater = makeUpdater(FakeArchetypeIndexer())
        await updater.update()

        #expect(updater.state == .idle)
        #expect(updater.lastUpdated == clock.value)
        #expect(makeUpdater(FakeArchetypeIndexer()).lastUpdated == clock.value)
    }

    @Test func aFailedRefreshShowsAMessageAndKeepsTheOldDate() async {
        let indexer = FakeArchetypeIndexer()
        let updater = makeUpdater(indexer)
        await updater.update()
        let firstDate = clock.value

        clock.value += 60
        indexer.error.value = URLError(.notConnectedToInternet)
        await updater.update()

        #expect(updater.state == .failed(.errorOfflineMessage))
        #expect(updater.lastUpdated == firstDate)
    }

    @Test func aFreshCacheIsNotRefreshedAtLaunch() async {
        defaults.set(clock.value, forKey: ArchetypeCatalogUpdater.Constants.lastUpdatedKey)
        let indexer = FakeArchetypeIndexer()

        await makeUpdater(indexer).updateIfStale()

        #expect(indexer.runs.value == 0)
    }

    @Test func aWeekOldCacheIsRefreshed() async {
        defaults.set(clock.value.addingTimeInterval(-ArchetypeCatalogUpdater.Constants.maxAge - 60), forKey: ArchetypeCatalogUpdater.Constants.lastUpdatedKey)
        let indexer = FakeArchetypeIndexer()

        await makeUpdater(indexer).updateIfStale()

        #expect(indexer.runs.value == 1)
    }

    private func makeUpdater(_ indexer: FakeArchetypeIndexer) -> ArchetypeCatalogUpdater {
        let clock = clock
        return ArchetypeCatalogUpdater(indexer: indexer, defaults: defaults, now: { clock.value })
    }
}

private nonisolated final class FakeArchetypeIndexer: ArchetypeIndexing {
    let runs = LockedBox(0)
    let error = LockedBox<(any Error & Sendable)?>(nil)

    func indexArchetypes() async throws {
        runs.update { $0 += 1 }
        if let error = error.value { throw error }
    }
}
