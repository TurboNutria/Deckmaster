import SwiftData

nonisolated enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels: [any PersistentModel.Type] = [
        CatalogSeries.self, CatalogSet.self, CatalogCard.self,
    ]

    static let userDataModels: [any PersistentModel.Type] = [
        TrainerProfile.self, OwnedCard.self,
    ]
}
