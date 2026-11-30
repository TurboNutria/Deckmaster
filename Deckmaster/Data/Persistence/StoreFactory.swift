import Foundation
import SwiftData

/// Builds the app's single container with its two stores.
///
/// Both configurations must be named: unnamed configurations are all called
/// "default", and inserting then fails with "Can't assign an object to a store
/// that does not contain the object's entity".
nonisolated enum StoreFactory {
    static let catalogName = "Catalog"
    static let userDataName = "UserData"
    static let storeExtension = "store"
    static let iCloudContainer = "iCloud.dev.aurasilos.Deckmaster"

    /// Only the trainer's own data can sync; the catalog can always be
    /// downloaded again. Tests, previews and sample data keep `.none`.
    static func makeContainer(
        at location: StoreLocation = .applicationSupport,
        userDataCloudKit: ModelConfiguration.CloudKitDatabase = .none
    ) throws -> ModelContainer {
        if case .directory(let folder) = location {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        let catalog = configuration(catalogName, models: CurrentSchema.catalogModels, at: location, cloudKit: .none)
        let userData = configuration(userDataName, models: CurrentSchema.userDataModels, at: location, cloudKit: userDataCloudKit)
        return try ModelContainer(
            for: Schema(versionedSchema: CurrentSchema.self),
            migrationPlan: DeckmasterMigrationPlan.self,
            configurations: [catalog, userData]
        )
    }

    static func configuration(
        _ name: String,
        models: [any PersistentModel.Type],
        at location: StoreLocation,
        cloudKit: ModelConfiguration.CloudKitDatabase
    ) -> ModelConfiguration {
        let schema = Schema(models)
        switch location {
        case .inMemory:
            return ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: cloudKit)
        case .directory(let folder):
            return ModelConfiguration(name, schema: schema, url: folder.appending(path: name).appendingPathExtension(storeExtension), cloudKitDatabase: cloudKit)
        }
    }
}
