import Foundation
import SwiftData
import Testing
@testable import Deckmaster

/// Stores written by earlier milestones open with the current schema and keep their data.
struct MigrationTests {
    private let folder = URL.temporaryDirectory.appending(path: "MigrationTests-\(UUID().uuidString)")

    @Test func aVersionOneStoreKeepsItsCollectionAndGainsDecks() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        try writeVersionOneStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [3])
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["Aura"])
        #expect(try context.fetchCount(FetchDescriptor<CatalogCard>()) == 1)

        context.insert(Deck(name: "Dragapult", format: .standard))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<Deck>()) == 1)
    }

    @Test func aVersionTwoStoreKeepsItsDecksAndGainsMatches() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let deckID = try writeVersionTwoStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        #expect(deck.uuid == deckID)
        #expect(deck.name == "Zekrom")
        #expect(deck.format == .expanded)
        #expect(deck.archetypeID == "custom-zekrom")
        let version = try #require(deck.currentVersion)
        #expect(version.number == 2)
        #expect(version.sortedCards.map(\.cardID) == ["sv06-128", "sv02-185"])
        #expect(version.matchCount == 0)
        #expect(try context.fetch(FetchDescriptor<CustomArchetype>()).map(\.name) == ["Zekrom Box"])
        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [3])

        let match = Match(date: .now, result: .win)
        context.insert(match)
        match.version = version
        context.insert(CachedArchetype(archetypeID: "dragapult-ex", name: "Dragapult ex"))
        try context.save()
        #expect(version.matchCount == 1)
        #expect(try context.fetchCount(FetchDescriptor<CachedArchetype>()) == 1)
    }

    /// The container M1 shipped with, closed before returning.
    private func writeVersionOneStores() throws {
        let context = ModelContext(try container(for: SchemaV1.self, catalog: SchemaV1.catalogModels, userData: SchemaV1.userDataModels))
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 184))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 3))
        context.insert(TrainerProfile(name: "Aura"))
        try context.save()
    }

    /// The container M2 shipped with: a deck on its second version.
    private func writeVersionTwoStores() throws -> UUID {
        let context = ModelContext(try container(for: SchemaV2.self, catalog: SchemaV2.catalogModels, userData: SchemaV2.userDataModels))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 3))
        context.insert(SchemaV2.CustomArchetype(name: "Zekrom Box"))

        let deck = SchemaV2.Deck(name: "Zekrom")
        deck.formatRaw = GameFormat.expanded.rawValue
        deck.archetypeID = "custom-zekrom"
        context.insert(deck)
        for number in 1...2 {
            let version = SchemaV2.DeckVersion(number: number)
            context.insert(version)
            version.deck = deck
            for (position, cardID) in ["sv06-128", "sv02-185"].enumerated() {
                let card = SchemaV2.DeckCard(cardID: cardID, name: cardID, count: 4, position: position)
                context.insert(card)
                card.version = version
            }
        }
        try context.save()
        return deck.uuid
    }

    private func container(
        for schema: any VersionedSchema.Type,
        catalog: [any PersistentModel.Type],
        userData: [any PersistentModel.Type]
    ) throws -> ModelContainer {
        let location = StoreLocation.directory(folder)
        return try ModelContainer(
            for: Schema(versionedSchema: schema),
            configurations: [
                StoreFactory.configuration(StoreFactory.catalogName, models: catalog, at: location, cloudKit: .none),
                StoreFactory.configuration(StoreFactory.userDataName, models: userData, at: location, cloudKit: .none),
            ]
        )
    }
}
