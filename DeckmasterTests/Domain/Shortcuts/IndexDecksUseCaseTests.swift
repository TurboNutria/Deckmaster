import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct IndexDecksUseCaseTests {
    private final class FakeIndexer: DeckIndexing {
        var indexed: [[DeckSnapshot]] = []
        func reindex(_ decks: [DeckSnapshot]) async {
            indexed.append(decks)
        }
    }

    @Test func indexesTheDecksThatAreNotArchived() async throws {
        let context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        try decks.createDeck(name: "Zekrom", format: .standard, cards: [])
        let old = try decks.createDeck(name: "Old Box", format: .standard, cards: [])
        try decks.setArchived(true, deckID: old)
        let indexer = FakeIndexer()

        await IndexDecksUseCase(shortcuts: SwiftDataShortcutsReader(context: context), indexer: indexer).execute()

        #expect(indexer.indexed.map { $0.map(\.name) } == [["Zekrom"]])
    }
}
