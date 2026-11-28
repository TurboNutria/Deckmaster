import Foundation

/// Folds a custom archetype into another, custom or from Limitless: for a
/// rival first logged by hand and later named by Limitless.
struct MergeArchetypeUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    func execute(archetypeID: String, into targetID: String) throws {
        try decks.mergeArchetype(archetypeID, into: targetID)
    }
}
