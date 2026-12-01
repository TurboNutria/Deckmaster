import SwiftData

/// Favorite decks. `Deck` gains `isFavorite`, so it and everything linked to
/// it (`DeckVersion`, `DeckCard`, `Match`, `Tournament`, `TestingSession`)
/// move here, and SchemaV4 keeps frozen copies; the stage from V6 is lightweight.
nonisolated enum SchemaV7: VersionedSchema {
    static let versionIdentifier = Schema.Version(7, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels = SchemaV6.catalogModels

    static let userDataModels: [any PersistentModel.Type] = SchemaV1.userDataModels + [
        Deck.self, DeckVersion.self, DeckCard.self, SchemaV2.CustomArchetype.self, Match.self, Tournament.self,
        TestingSession.self, SchemaV6.Binder.self, SchemaV6.BinderCard.self,
    ]
}
