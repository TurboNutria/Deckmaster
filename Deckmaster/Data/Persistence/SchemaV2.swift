import SwiftData

/// M2: decks. Adds models only; the V1 ones are reused unchanged, so the
/// stage from V1 is lightweight.
nonisolated enum SchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels = SchemaV1.catalogModels

    static let userDataModels: [any PersistentModel.Type] = SchemaV1.userDataModels + [
        Deck.self, DeckVersion.self, DeckCard.self, CustomArchetype.self,
    ]
}
