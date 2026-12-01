import SwiftData

/// Testing sessions. Matches gain their session, so `Match` and everything
/// linked to it (`Tournament`, `Deck`, `DeckVersion`, `DeckCard`) move here,
/// and SchemaV3 keeps frozen copies; the stage from V3 is lightweight.
/// Since V7 its deck and play models are frozen copies too.
nonisolated enum SchemaV4: VersionedSchema {
    static let versionIdentifier = Schema.Version(4, 0, 0)

    static var models: [any PersistentModel.Type] {
        catalogModels + userDataModels
    }

    static let catalogModels = SchemaV3.catalogModels

    static let userDataModels: [any PersistentModel.Type] = SchemaV1.userDataModels + [
        Deck.self, DeckVersion.self, DeckCard.self, SchemaV2.CustomArchetype.self, Match.self, Tournament.self,
        TestingSession.self,
    ]
}
