import Foundation
import SwiftData

/// Builds the app's `ModelContainer`.
///
/// Currently ONE local store holding every model, because iCloud is off for the
/// prototype (see `container(inMemory:)` for why the two-store split is
/// deferred rather than merely unused).
///
/// The model lists below still record the intended partition, and the models
/// themselves still obey the CloudKit constraints — no uniqueness constraints,
/// defaults on every stored property, optional relationships — so that turning
/// iCloud on later is a store change and not a schema migration.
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

    /// Every model, in one store.
    static let fullSchema = Schema(userModels + catalogModels)

    /// - Parameter inMemory: use for previews and tests; skips the file on disk.
    static func container(inMemory: Bool = false) throws -> ModelContainer {
        // ONE configuration, holding every model.
        //
        // The two-store split this type describes above is the right shape once
        // iCloud is on: the catalog is large, identical for every user and
        // re-downloadable, so it has no business in anyone's iCloud quota.
        //
        // It is deferred because a container with two configurations could not
        // place these models: the first insert into the user store trapped with
        // "Can't assign an object to a store that does not contain the object's
        // entity" — an ObjC exception, so `try` cannot catch it and the app
        // dies. With CloudKit off the split buys nothing anyway, since both
        // stores would be plain local files.
        //
        // Restore it in the same change that turns iCloud on, and verify an
        // insert into EACH store before believing it works.
        let configuration: ModelConfiguration

        if inMemory {
            configuration = ModelConfiguration(
                "Deckmaster",
                schema: fullSchema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        } else {
            // Passing a bare name lets SwiftData derive a URL inside Application
            // Support, but it does not create that directory — on a fresh install
            // the store then fails to open. Create it and pass an explicit URL.
            let directory = try storeDirectory()
            configuration = ModelConfiguration(
                "Deckmaster",
                schema: fullSchema,
                url: directory.appending(path: "Deckmaster.store"),
                cloudKitDatabase: .none
            )
        }

        return try ModelContainer(for: fullSchema, configurations: configuration)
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
