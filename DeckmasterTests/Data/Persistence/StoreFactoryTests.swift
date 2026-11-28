import Foundation
import SwiftData
import Testing
@testable import Deckmaster

/// Regression for the August spike: two unnamed configurations crashed on insert.
struct StoreFactoryTests {
    @Test func inMemoryContainerAcceptsModelsFromBothStores() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        insertOneOfEach(into: context)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<CatalogCard>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<OwnedCard>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<TrainerProfile>()) == 1)
    }

    @Test func onDiskEachModelLandsInItsOwnStore() throws {
        let folder = URL.temporaryDirectory.appending(path: "StoreFactoryTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }

        let container = try StoreFactory.makeContainer(at: .directory(folder))
        let context = ModelContext(container)
        insertOneOfEach(into: context)
        try context.save()

        let catalog = try ModelContext(storeAlone(StoreFactory.catalogName, models: CurrentSchema.catalogModels, in: folder))
        #expect(try catalog.fetchCount(FetchDescriptor<CatalogCard>()) == 1)

        let userData = try ModelContext(storeAlone(StoreFactory.userDataName, models: CurrentSchema.userDataModels, in: folder))
        #expect(try userData.fetchCount(FetchDescriptor<OwnedCard>()) == 1)
        #expect(try userData.fetchCount(FetchDescriptor<TrainerProfile>()) == 1)
        #expect(try userData.fetchCount(FetchDescriptor<Deck>()) == 1)
        #expect(try userData.fetchCount(FetchDescriptor<Match>()) == 1)
        #expect(try userData.fetchCount(FetchDescriptor<Tournament>()) == 1)
        #expect(try catalog.fetchCount(FetchDescriptor<CachedArchetype>()) == 1)
    }

    @Test func deletingASeriesDeletesItsSets() throws {
        let context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let series = CatalogSeries(seriesID: "sv", name: "Scarlet & Violet")
        let set = CatalogSet(setID: "sv02", name: "Paldea Evolved")
        context.insert(series)
        set.series = series
        try context.save()

        context.delete(series)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<CatalogSet>()) == 0)
    }

    private func insertOneOfEach(into context: ModelContext) {
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 184))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 2))
        context.insert(TrainerProfile(name: "Aura"))
        context.insert(Deck(name: "Dragapult", format: .standard))
        context.insert(Match(date: .now, result: .win))
        context.insert(Tournament(name: "League Cup", date: .now, category: .leagueCup))
        context.insert(CachedArchetype(archetypeID: "dragapult-ex", name: "Dragapult ex"))
    }

    /// Opens one store file with only its own models, to prove what it contains.
    private func storeAlone(_ name: String, models: [any PersistentModel.Type], in folder: URL) throws -> ModelContainer {
        let configuration = StoreFactory.configuration(name, models: models, at: .directory(folder), cloudKit: .none)
        return try ModelContainer(for: Schema(models), configurations: [configuration])
    }
}
