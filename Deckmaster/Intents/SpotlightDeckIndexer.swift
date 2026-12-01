import AppIntents
import CoreSpotlight
import OSLog

/// Replaces Spotlight's decks with the current ones, so renamed, archived
/// and deleted decks don't linger, and refreshes the deck names Siri's
/// phrases expand to.
struct SpotlightDeckIndexer: DeckIndexing {
    func reindex(_ decks: [DeckSnapshot]) async {
        let index = CSSearchableIndex.default()
        do {
            try await index.deleteAppEntities(ofType: DeckEntity.self)
            try await index.indexAppEntities(decks.map(DeckEntity.init))
        } catch {
            Logger.shortcuts.error("Indexing decks failed: \(error)")
        }
        DeckmasterShortcuts.updateAppShortcutParameters()
    }
}
