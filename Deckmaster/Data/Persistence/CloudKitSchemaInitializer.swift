#if DEBUG
import CoreData
import Foundation
import OSLog
import SwiftData

/// Creates every synced record type in the CloudKit Development environment.
///
/// CloudKit only adds a type there when a record of it is first uploaded, so a
/// type never used while testing would be missing from Production. Run it
/// after any change to the synced models, then deploy the schema in CloudKit
/// Console. It uses a throwaway store, so the real one is never touched.
nonisolated enum CloudKitSchemaInitializer {
    private enum Constants {
        static let scratchFolder = "CloudKitSchema"
    }

    enum InitializerError: Error {
        case modelUnavailable
    }

    static func run(models: [any PersistentModel.Type] = CurrentSchema.userDataModels) throws {
        guard let model = NSManagedObjectModel.makeManagedObjectModel(for: models) else {
            throw InitializerError.modelUnavailable
        }
        let folder = URL.temporaryDirectory.appending(path: Constants.scratchFolder)
        try? FileManager.default.removeItem(at: folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        let description = NSPersistentStoreDescription(
            url: folder.appending(path: StoreFactory.userDataName).appendingPathExtension(StoreFactory.storeExtension)
        )
        description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
            containerIdentifier: StoreFactory.iCloudContainer
        )
        description.shouldAddStoreAsynchronously = false

        let container = NSPersistentCloudKitContainer(name: StoreFactory.userDataName, managedObjectModel: model)
        container.persistentStoreDescriptions = [description]
        var loadError: (any Error)?
        container.loadPersistentStores { _, error in loadError = error }
        if let loadError { throw loadError }
        // Runs before the folder is deleted, whether or not the schema succeeds.
        defer {
            for store in container.persistentStoreCoordinator.persistentStores {
                try? container.persistentStoreCoordinator.remove(store)
            }
        }

        Logger.sync.info("Initializing the CloudKit schema for \(models.count, privacy: .public) models")
        try container.initializeCloudKitSchema()
        Logger.sync.info("CloudKit schema initialized")
    }
}
#endif
