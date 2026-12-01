import SwiftData

/// Binders. Adds `Binder` and `BinderCard` to the trainer's synced data; no
/// existing model changes, so the stage from V5 is lightweight.
nonisolated enum SchemaV6: VersionedSchema {
    static let versionIdentifier = Schema.Version(6, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels = SchemaV5.catalogModels

    static let userDataModels: [any PersistentModel.Type] = SchemaV5.userDataModels + [
        Binder.self, BinderCard.self,
    ]
}
