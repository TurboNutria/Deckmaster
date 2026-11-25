import Foundation
import Testing
@testable import Deckmaster

struct CatalogUpdaterTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let clock = LockedBox(Date(timeIntervalSince1970: 1_800_000_000))

    @Test func aCompleteUpdateIsRemembered() async {
        let updater = makeUpdater(FakeCatalogIndexer(.succeed(sets: 3)))
        await updater.update()

        #expect(updater.state == .idle)
        #expect(updater.lastUpdated == clock.value)
        #expect(makeUpdater(FakeCatalogIndexer(.succeed(sets: 0))).lastUpdated == clock.value)
    }

    @Test func aFailedUpdateShowsAMessageAndKeepsTheOldDate() async {
        let indexer = FakeCatalogIndexer(.succeed(sets: 1))
        let updater = makeUpdater(indexer)
        await updater.update()
        let firstDate = clock.value

        clock.value += 60
        indexer.behaviour.value = .fail(URLError(.notConnectedToInternet))
        await updater.update()

        #expect(updater.state == .failed("You’re offline. Connect to the internet and try again."))
        #expect(updater.lastUpdated == firstDate)
    }

    @Test(arguments: [
        (age: nil as TimeInterval?, isStale: true),
        (age: 60, isStale: false),
        (age: CatalogUpdater.maxAge + 60, isStale: true),
    ])
    func staleness(age: TimeInterval?, isStale: Bool) {
        if let age {
            defaults.set(clock.value.addingTimeInterval(-age), forKey: CatalogUpdater.lastUpdatedKey)
        }
        #expect(makeUpdater(FakeCatalogIndexer(.succeed(sets: 0))).isStale == isStale)
    }

    @Test func theLaunchCheckSkipsAFreshIndex() async {
        defaults.set(clock.value, forKey: CatalogUpdater.lastUpdatedKey)
        let indexer = FakeCatalogIndexer(.succeed(sets: 1))

        await makeUpdater(indexer).updateIfStale()

        #expect(indexer.runs.value == 0)
    }

    @Test func overlappingUpdatesShareOneRun() async {
        let indexer = FakeCatalogIndexer(.waitForCancellation)
        let updater = makeUpdater(indexer)

        let first = Task { await updater.update() }
        while indexer.runs.value == 0 { await Task.yield() }
        let second = Task { await updater.update() }
        for _ in 0..<10 { await Task.yield() }
        updater.cancel()
        await first.value
        await second.value

        #expect(indexer.runs.value == 1)
        #expect(updater.state == .idle)
        #expect(updater.lastUpdated == nil)
    }

    @Test func onboardingDownloadsCountAsAnUpdate() async throws {
        let updater = makeUpdater(FakeCatalogIndexer(.succeed(sets: 2)))
        let reports = LockedBox<[CatalogIndexProgress]>([])

        try await updater.indexCatalog { progress in reports.update { $0.append(progress) } }

        #expect(reports.value.last == CatalogIndexProgress(completedSets: 2, totalSets: 2))
        #expect(updater.lastUpdated == clock.value)
    }

    private func makeUpdater(_ indexer: FakeCatalogIndexer) -> CatalogUpdater {
        let clock = clock
        return CatalogUpdater(indexer: indexer, defaults: defaults, now: { clock.value })
    }
}
