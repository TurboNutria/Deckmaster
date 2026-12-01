import SwiftData

/// M3: play. Adds matches, tournaments and the Limitless archetype cache;
/// deck versions gain their matches. `Deck`, `DeckVersion` and `DeckCard`
/// move here, and SchemaV2 keeps frozen copies, so the stage from V2 is lightweight.
/// Since V4 its deck and play models are frozen copies too.
nonisolated enum SchemaV3: VersionedSchema {
    static let versionIdentifier = Schema.Version(3, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels: [any PersistentModel.Type] = SchemaV1.catalogModels + [
        CachedArchetype.self,
    ]

    static let userDataModels: [any PersistentModel.Type] = SchemaV1.userDataModels + [
        Deck.self, DeckVersion.self, DeckCard.self, SchemaV2.CustomArchetype.self, Match.self, Tournament.self,
    ]
}
