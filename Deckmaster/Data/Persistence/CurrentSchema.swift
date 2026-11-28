import SwiftData

/// The schema the app opens. The rest of the app uses the names below;
/// a new schema version only moves them.
typealias CurrentSchema = SchemaV2

typealias CatalogSeries = SchemaV1.CatalogSeries
typealias CatalogSet = SchemaV1.CatalogSet
typealias CatalogCard = SchemaV1.CatalogCard
typealias TrainerProfile = SchemaV1.TrainerProfile
typealias OwnedCard = SchemaV1.OwnedCard
typealias Deck = SchemaV2.Deck
typealias DeckVersion = SchemaV2.DeckVersion
typealias DeckCard = SchemaV2.DeckCard
typealias CustomArchetype = SchemaV2.CustomArchetype
