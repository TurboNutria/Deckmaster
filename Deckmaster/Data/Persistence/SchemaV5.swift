import SwiftData

/// M4: community lists. Adds `CachedDeckList` to the catalog store; the
/// trainer's synced models don't change, so the stage from V4 is lightweight.
nonisolated enum SchemaV5: VersionedSchema {
    static let versionIdentifier = Schema.Version(5, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels: [any PersistentModel.Type] = SchemaV4.catalogModels + [
        CachedDeckList.self,
    ]

    static let userDataModels = SchemaV4.userDataModels
}
