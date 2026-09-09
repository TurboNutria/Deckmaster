import Foundation
import SwiftData

/// Builds the app's `ModelContainer`.
///
/// Two configurations share one container so SwiftUI still has a single
/// `.modelContainer` in the environment:
///
/// - **UserData** syncs through iCloud. Everything the user creates lives here,
///   and every model in it obeys the CloudKit constraints: no uniqueness
///   constraints, defaults on every stored property, optional relationships.
/// - **Catalog** is local-only TCGdex reference data. It is large, identical for
///   every user and re-downloadable, so syncing it would waste the user's iCloud
///   quota to no benefit.
enum DeckmasterStore {
    /// Models that sync through iCloud.
    static let userModels: [any PersistentModel.Type] = [
        CollectedCard.self,
        Deck.self,
        DeckEntry.self,
        Tournament.self,
    ]

    /// Models cached from TCGdex, never synced.
    static let catalogModels: [any PersistentModel.Type] = [
        CachedSeries.self,
        CachedSet.self,
        CachedCard.self,
    ]

    static let userSchema = Schema(userModels)
    static let catalogSchema = Schema(catalogModels)

    /// - Parameter inMemory: use for previews and tests; skips both files on disk.
    static func container(inMemory: Bool = false) throws -> ModelContainer {
        let userData: ModelConfiguration
        let catalog: ModelConfiguration

        if inMemory {
            userData = ModelConfiguration(
                "UserData",
                schema: userSchema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
            catalog = ModelConfiguration(
                "Catalog",
                schema: catalogSchema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        } else {
            // Passing a bare name lets SwiftData derive a URL inside Application
            // Support, but it does not create that directory — on a fresh install
            // the store then fails to open. Create it and pass explicit URLs.
            let directory = try storeDirectory()
            userData = ModelConfiguration(
                schema: userSchema,
                url: directory.appending(path: "UserData.store"),
                // `.automatic` turns itself off when the iCloud entitlement is
                // missing, so this stays local until the capability is added in Xcode.
                cloudKitDatabase: .automatic
            )
            catalog = ModelConfiguration(
                schema: catalogSchema,
                url: directory.appending(path: "Catalog.store"),
                cloudKitDatabase: .none
            )
        }

        return try ModelContainer(
            for: Schema(userModels + catalogModels),
            configurations: userData, catalog
        )
    }

    /// Application Support, created if it does not exist yet.
    private static func storeDirectory() throws -> URL {
        let directory = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }
}
