import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct ArchetypeIndexerTests {
    private let container: ModelContainer
    private let client = FakeLimitlessClient()
    private let indexer: ArchetypeIndexer

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        indexer = ArchetypeIndexer(modelContainer: container, client: client)
    }

    @Test func countsPlayersPerArchetypeAndFormat() async throws {
        try await indexer.indexArchetypes()

        // 5 Standard and 3 Expanded tournaments, each with the same standings.
        let honchkrow = try cached("rockets-honchkrow")
        #expect(honchkrow.name == "Rocket's Honchkrow")
        #expect(honchkrow.icons == ["honchkrow", "porygon2"])
        #expect(honchkrow.standardPlayerCount == 10)
        #expect(honchkrow.expandedPlayerCount == 6)
        #expect(try cached("dragapult-ex").playerCount(in: .standard) == 5)
    }

    @Test func skipsUnplacedDecksAndPlayersWithout() async throws {
        try await indexer.indexArchetypes()
        let ids = try ModelContext(container).fetch(FetchDescriptor<CachedArchetype>()).map(\.archetypeID)
        #expect(!ids.contains("other"))
        #expect(ids.count == 10)
    }

    @Test func readsOnlyTheBusiestTournaments() async throws {
        client.tournaments.value[.standard] = (1...12).map { (number: Int) in
            LimitlessTournament(id: "t\(number)", name: "Cup \(number)", date: "", players: number)
        }
        client.tournaments.value[.expanded] = []

        try await indexer.indexArchetypes()

        let read = Set(client.requests.value.filter { $0.hasPrefix("standings-") })
        #expect(read == Set((5...12).map { "standings-t\($0)" }))
    }

    @Test func anArchetypeThatDisappearsKeepsItsRowAtZero() async throws {
        let context = ModelContext(container)
        let old = CachedArchetype(archetypeID: "lost-box", name: "Lost Box")
        old.standardPlayerCount = 40
        context.insert(old)
        try context.save()

        try await indexer.indexArchetypes()

        let kept = try cached("lost-box")
        #expect(kept.name == "Lost Box")
        #expect(kept.standardPlayerCount == 0)
    }

    @Test func readingNothingKeepsTheCache() async throws {
        let context = ModelContext(container)
        let old = CachedArchetype(archetypeID: "lost-box", name: "Lost Box")
        old.standardPlayerCount = 40
        context.insert(old)
        try context.save()
        client.tournaments.value = [.standard: [], .expanded: []]

        try await indexer.indexArchetypes()

        #expect(try cached("lost-box").standardPlayerCount == 40)
    }

    @Test func aFailedStandingsReadFailsTheRefreshAndWritesNothing() async throws {
        client.failsStandings.value = true
        await #expect(throws: NetworkError.httpStatus(503)) { try await indexer.indexArchetypes() }
        #expect(try ModelContext(container).fetchCount(FetchDescriptor<CachedArchetype>()) == 0)
    }

    private func cached(_ id: String) throws -> CachedArchetype {
        let context = ModelContext(container)
        return try #require(try context.fetch(FetchDescriptor<CachedArchetype>(predicate: #Predicate { $0.archetypeID == id })).first)
    }
}
