import Foundation

/// Decks for Siri's and Shortcuts' pickers, and for Spotlight.
struct FindDecksUseCase {
    private let shortcuts: any ShortcutsReading

    init(shortcuts: any ShortcutsReading) {
        self.shortcuts = shortcuts
    }

    func execute(ids: [UUID]) throws -> [DeckSnapshot] {
        try shortcuts.decks(ids: ids)
    }

    func execute(matching query: String? = nil, limit: Int? = nil) throws -> [DeckSnapshot] {
        try shortcuts.decks(matching: query, limit: limit)
    }
}
