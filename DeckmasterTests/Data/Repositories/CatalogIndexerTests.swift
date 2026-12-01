import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CatalogIndexerTests {
    private let container: ModelContainer
    private let client = FakeTCGdexClient()
    private let indexer: CatalogIndexer

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        indexer = CatalogIndexer(modelContainer: container, client: client)
    }

    @Test func indexesSeriesSetsAndCards() async throws {
        try await indexer.indexCatalog()

        let context = ModelContext(container)
        let series = try context.fetch(FetchDescriptor<CatalogSeries>(sortBy: [SortDescriptor(\.seriesID)]))
        #expect(series.map(\.seriesID) == ["sv", "swsh"])

        let sets = try context.fetch(FetchDescriptor<CatalogSet>(sortBy: [SortDescriptor(\.setID)]))
        #expect(sets.map(\.setID) == ["sv02", "swshp"])
        #expect(sets.allSatisfy { $0.isIndexed })
        #expect(sets.first?.series?.seriesID == "sv")
        #expect(sets.first?.officialCardCount == 193)

        let iono = try #require(try card("sv02-185", in: context))
        #expect(iono.normalizedName == "iono")
        #expect(iono.numberKey == "185")
        #expect(iono.sortIndex == 3)
        #expect(iono.detailsFetchedAt == nil)
    }

    @Test func storesPTCGLCodesIncludingAliases() async throws {
        try await indexer.indexCatalog()

        let context = ModelContext(container)
        let codes = try context.fetch(FetchDescriptor<CatalogSet>(sortBy: [SortDescriptor(\.setID)])).map(\.ptcglCode)
        #expect(codes == ["PAL", "SP"])
    }

    @Test func neverDownloadsPokemonTCGPocket() async throws {
        try await indexer.indexCatalog()

        #expect(!client.requests.value.contains("series-tcgp"))
    }

    @Test func reportsProgressPerSet() async throws {
        let reports = LockedBox<[CatalogIndexProgress]>([])
        try await indexer.indexCatalog { progress in reports.update { $0.append(progress) } }

        #expect(reports.value.map(\.completedSets) == [0, 1, 2])
        #expect(reports.value.last?.fraction == 1)
    }

    @Test func aFailedSetIsTheOnlyOneFetchedNextTime() async throws {
        client.failing.value = ["set-swshp"]
        await #expect(throws: CatalogIndexError.incomplete(setIDs: ["swshp"])) {
            try await indexer.indexCatalog()
        }
        #expect(try card("sv02-185", in: ModelContext(container)) != nil)

        client.failing.value = []
        client.requests.value = []
        try await indexer.indexCatalog()

        #expect(client.requests.value.filter { $0.hasPrefix("set-") } == ["set-swshp"])
    }

    @Test func anUnchangedCatalogFetchesNoSets() async throws {
        try await indexer.indexCatalog()
        client.requests.value = []

        try await indexer.indexCatalog()

        #expect(client.requests.value.filter { $0.hasPrefix("set-") }.isEmpty)
    }

    @Test func artAddedLaterArrivesWithoutRefetchingTheSet() async throws {
        try await indexer.indexCatalog()
        let context = ModelContext(container)
        let paldeaEvolved = try #require(try context.fetch(FetchDescriptor<CatalogSet>(predicate: #Predicate { $0.setID == "sv02" })).first)
        paldeaEvolved.logoURL = nil
        paldeaEvolved.symbolURL = nil
        try context.save()
        client.requests.value = []

        try await indexer.indexCatalog()

        let reloaded = try #require(try ModelContext(container).fetch(FetchDescriptor<CatalogSet>(predicate: #Predicate { $0.setID == "sv02" })).first)
        #expect(reloaded.logoURL == URL(string: "https://assets.tcgdex.net/en/sv/sv02/logo"))
        #expect(reloaded.symbolURL == URL(string: "https://assets.tcgdex.net/univ/sv/sv02/symbol"))
        #expect(client.requests.value.filter { $0.hasPrefix("set-") }.isEmpty)
    }

    @Test func aBriefWithoutArtKeepsTheStoredArt() {
        let set = CatalogSet(setID: "sv02", name: "Paldea Evolved")
        let logo = URL(string: "https://assets.tcgdex.net/en/sv/sv02/logo")
        set.logoURL = logo
        let brief = TCGdexSetBrief(
            id: "sv02", name: "Paldea Evolved", logo: nil, symbol: nil,
            cardCount: TCGdexCardCount(official: 193, total: 279)
        )

        set.updateArt(from: brief)

        #expect(set.logoURL == logo)
        #expect(set.symbolURL == nil)
    }

    @Test func reindexingKeepsDownloadedDetails() async throws {
        try await indexer.indexCatalog()
        let context = ModelContext(container)
        let iono = try #require(try card("sv02-185", in: context))
        iono.rarity = "Uncommon"
        iono.detailsFetchedAt = .distantPast
        try context.fetch(FetchDescriptor<CatalogSet>()).forEach { $0.isIndexed = false }
        try context.save()

        try await indexer.indexCatalog()

        let reloaded = try #require(try card("sv02-185", in: ModelContext(container)))
        #expect(reloaded.rarity == "Uncommon")
        #expect(reloaded.detailsFetchedAt == .distantPast)
        #expect(try ModelContext(container).fetchCount(FetchDescriptor<CatalogCard>()) == 7)
    }

    private func card(_ cardID: String, in context: ModelContext) throws -> CatalogCard? {
        try context.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.cardID == cardID })).first
    }
}
