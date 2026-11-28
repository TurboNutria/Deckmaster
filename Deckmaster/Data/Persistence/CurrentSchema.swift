import SwiftData

/// The schema the app opens. The rest of the app uses the names below;
/// a new schema version only moves them.
typealias CurrentSchema = SchemaV3

typealias CatalogSeries = SchemaV1.CatalogSeries
typealias CatalogSet = SchemaV1.CatalogSet
typealias CatalogCard = SchemaV1.CatalogCard
typealias CachedArchetype = SchemaV3.CachedArchetype
typealias TrainerProfile = SchemaV1.TrainerProfile
typealias OwnedCard = SchemaV1.OwnedCard
typealias Deck = SchemaV3.Deck
typealias DeckVersion = SchemaV3.DeckVersion
typealias DeckCard = SchemaV3.DeckCard
typealias CustomArchetype = SchemaV2.CustomArchetype
typealias Match = SchemaV3.Match
typealias Tournament = SchemaV3.Tournament
