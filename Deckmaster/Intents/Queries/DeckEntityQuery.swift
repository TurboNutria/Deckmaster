import AppIntents
import CoreSpotlight
import Foundation

/// Decks by id, by name, and the recently played ones as suggestions.
/// On iOS 27 the system can also ask it to refresh Spotlight.
struct DeckEntityQuery: EntityStringQuery {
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

    @MainActor
    fileprivate func reindexAll() async {
        await IndexDecksUseCase(shortcuts: dependencies.shortcuts, indexer: dependencies.deckIndexer).execute()
    }

    @MainActor
    private var findDecks: FindDecksUseCase {
        FindDecksUseCase(shortcuts: dependencies.shortcuts)
    }
}

/// System-driven reindexing. Before iOS 27 and macOS 27 the app's own indexing keeps
/// Spotlight current.
@available(iOS 27, macOS 27, *)
extension DeckEntityQuery: IndexedEntityQuery {
    // Off the main actor: the index description can't cross to it. Only the reads hop.
    nonisolated func reindexEntities(for identifiers: [UUID], indexDescription: CSSearchableIndexDescription) async throws {
        try await CSSearchableIndex.default().indexAppEntities(entities(for: identifiers))
    }

    nonisolated func reindexAllEntities(indexDescription: CSSearchableIndexDescription) async throws {
        await reindexAll()
    }
}
