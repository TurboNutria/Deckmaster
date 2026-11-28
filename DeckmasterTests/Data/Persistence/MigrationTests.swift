import Foundation
import SwiftData
import Testing
@testable import Deckmaster

/// A store written by M1 opens with the current schema and keeps its data.
struct MigrationTests {
    @Test func aVersionOneStoreKeepsItsCollectionAndGainsDecks() throws {
        let folder = URL.temporaryDirectory.appending(path: "MigrationTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        try writeVersionOneStores(in: folder)

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [3])
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["Aura"])
        #expect(try context.fetchCount(FetchDescriptor<CatalogCard>()) == 1)

        context.insert(Deck(name: "Dragapult", format: .standard))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<Deck>()) == 1)
    }

    /// The container M1 shipped with, closed before returning.
    private func writeVersionOneStores(in folder: URL) throws {
        let location = StoreLocation.directory(folder)
        let container = try ModelContainer(
            for: Schema(versionedSchema: SchemaV1.self),
            configurations: [
                StoreFactory.configuration(StoreFactory.catalogName, models: SchemaV1.catalogModels, at: location, cloudKit: .none),
                StoreFactory.configuration(StoreFactory.userDataName, models: SchemaV1.userDataModels, at: location, cloudKit: .none),
            ]
        )
        let context = ModelContext(container)
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 184))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 3))
        context.insert(TrainerProfile(name: "Aura"))
        try context.save()
    }
}
