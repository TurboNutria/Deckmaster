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

    @Test func keepsTheTopListsOfEveryTournamentRead() async throws {
        try await indexer.indexArchetypes()

        let lists = try ModelContext(container).fetch(FetchDescriptor<CachedDeckList>())
        // Honchkrow (1st) and Dragapult (4th) in 5 Standard and 3 Expanded tournaments.
        // The 30-card list and the one in another shape are left out.
        #expect(lists.count == 16)
        #expect(Set(lists.map(\.archetypeID)) == ["rockets-honchkrow", "dragapult-ex"])
        #expect(lists.filter { $0.format == .expanded }.count == 6)

        let honchkrow = try #require(lists.first { $0.archetypeID == "rockets-honchkrow" && $0.tournamentID == "6b09cc81ada8eea1c94d4083" })
        #expect(honchkrow.placing == 1)
        #expect(honchkrow.playerCount == 52)
        #expect(honchkrow.tournamentName == "Saturday's Random Tourney (Open)")
        #expect(honchkrow.tournamentDate == (try Date("2026-11-28T14:00:00Z", strategy: .iso8601)))
        #expect(honchkrow.record == WinLossRecord(wins: 9, losses: 1))
        #expect(honchkrow.cardCount == 60)
        #expect(PTCGLCodec.decode(honchkrow.listText).list.cardCount == 60)
    }

    @Test func aRefreshWithListsReplacesTheOldOnes() async throws {
        let context = ModelContext(container)
        context.insert(CachedDeckList(draft: .sample(archetypeID: "lost-box", tournamentID: "old"), updatedAt: .distantPast))
        try context.save()

        try await indexer.indexArchetypes()

        let ids = try ModelContext(container).fetch(FetchDescriptor<CachedDeckList>()).map(\.archetypeID)
        #expect(!ids.contains("lost-box"))
        #expect(!ids.isEmpty)
    }

    @Test func tournamentsStillRunningLeaveTheOldListsAlone() async throws {
        let context = ModelContext(container)
        context.insert(CachedDeckList(draft: .sample(tournamentID: "old"), updatedAt: .distantPast))
        try context.save()
        client.standings.value = [LimitlessStanding(deck: LimitlessDeck(id: "dragapult-ex", name: "Dragapult", icons: nil))]

        try await indexer.indexArchetypes()

        let lists = try ModelContext(container).fetch(FetchDescriptor<CachedDeckList>())
        #expect(lists.map(\.tournamentID) == ["old"])
        #expect(try cached("dragapult-ex").standardPlayerCount == 5, "Archetypes still update")
    }

    private func cached(_ id: String) throws -> CachedArchetype {
        let context = ModelContext(container)
        return try #require(try context.fetch(FetchDescriptor<CachedArchetype>(predicate: #Predicate { $0.archetypeID == id })).first)
    }
}
