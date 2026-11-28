import Foundation

/// Archived decks leave the sidebar and the Decks grid, and show under their own filter.
struct SetDeckArchivedUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    func execute(_ isArchived: Bool, deckID: UUID) throws {
        try decks.setArchived(isArchived, deckID: deckID)
    }
}
