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

// The rest of the app uses these names. A new schema version only moves them.
typealias CatalogSeries = SchemaV1.CatalogSeries
typealias CatalogSet = SchemaV1.CatalogSet
typealias CatalogCard = SchemaV1.CatalogCard
typealias TrainerProfile = SchemaV1.TrainerProfile
typealias OwnedCard = SchemaV1.OwnedCard
