import AppIntents
import CoreSpotlight
import Foundation

/// Decks by id, by name, and the recently played ones as suggestions.
/// The system can also ask it to refresh Spotlight.
struct DeckEntityQuery: EntityStringQuery, IndexedEntityQuery {
    private enum Constants {
        static let suggestionLimit = 12
    }

    @Dependency private var dependencies: AppDependencies

    @MainActor
    func entities(for identifiers: [UUID]) async throws -> [DeckEntity] {
        try findDecks.execute(ids: identifiers).map(DeckEntity.init)
    }

    @MainActor
    func entities(matching string: String) async throws -> [DeckEntity] {
        try findDecks.execute(matching: string).map(DeckEntity.init)
    }

    @MainActor
    func suggestedEntities() async throws -> [DeckEntity] {
        try findDecks.execute(limit: Constants.suggestionLimit).map(DeckEntity.init)
    }

    // Off the main actor: the index description can't cross to it. Only the reads hop.
    nonisolated func reindexEntities(for identifiers: [UUID], indexDescription: CSSearchableIndexDescription) async throws {
        try await CSSearchableIndex.default().indexAppEntities(entities(for: identifiers))
    }

    nonisolated func reindexAllEntities(indexDescription: CSSearchableIndexDescription) async throws {
        await reindexAll()
    }

    @MainActor
    private func reindexAll() async {
        await IndexDecksUseCase(shortcuts: dependencies.shortcuts, indexer: dependencies.deckIndexer).execute()
    }

    @MainActor
    private var findDecks: FindDecksUseCase {
        FindDecksUseCase(shortcuts: dependencies.shortcuts)
    }
}
