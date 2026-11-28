import Foundation

struct DeleteArchetypeUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    func execute(archetypeID: String) throws {
        try decks.deleteArchetype(archetypeID)
    }
}
