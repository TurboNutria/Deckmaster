/// Puts the decks in Spotlight, archived ones left out.
struct IndexDecksUseCase {
    private let shortcuts: any ShortcutsReading
    private let indexer: any DeckIndexing

    init(shortcuts: any ShortcutsReading, indexer: any DeckIndexing) {
        self.shortcuts = shortcuts
        self.indexer = indexer
    }

    func execute() async {
        guard let decks = try? shortcuts.decks(matching: nil, limit: nil) else { return }
        await indexer.reindex(decks)
    }
}
