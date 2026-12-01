import Foundation

/// Favorite decks are the ones the sidebar lists under Decks.
struct SetDeckFavoriteUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    func execute(_ isFavorite: Bool, deckID: UUID) throws {
        try decks.setFavorite(isFavorite, deckID: deckID)
    }
}
