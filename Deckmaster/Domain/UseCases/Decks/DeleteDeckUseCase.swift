import Foundation

/// Deletes a deck with all its versions. It can't be undone.
struct DeleteDeckUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    func execute(deckID: UUID) throws {
        try decks.deleteDeck(deckID: deckID)
    }
}
