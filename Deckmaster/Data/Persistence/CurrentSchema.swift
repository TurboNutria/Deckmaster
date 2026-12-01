import SwiftData

/// The schema the app opens. The rest of the app uses the names below;
/// a new schema version only moves them.
typealias CurrentSchema = SchemaV6

typealias CatalogSeries = SchemaV1.CatalogSeries
typealias CatalogSet = SchemaV1.CatalogSet
typealias CatalogCard = SchemaV1.CatalogCard
typealias CachedArchetype = SchemaV3.CachedArchetype
typealias CachedDeckList = SchemaV5.CachedDeckList
typealias TrainerProfile = SchemaV1.TrainerProfile
typealias OwnedCard = SchemaV1.OwnedCard
typealias Deck = SchemaV4.Deck
typealias DeckVersion = SchemaV4.DeckVersion
typealias DeckCard = SchemaV4.DeckCard
typealias CustomArchetype = SchemaV2.CustomArchetype
typealias Match = SchemaV4.Match
typealias Tournament = SchemaV4.Tournament
typealias TestingSession = SchemaV4.TestingSession
typealias Binder = SchemaV6.Binder
typealias BinderCard = SchemaV6.BinderCard
