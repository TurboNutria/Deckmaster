import Foundation

/// Renames a custom archetype. A blank name changes nothing.
struct RenameArchetypeUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    func execute(archetypeID: String, name: String) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try decks.renameArchetype(archetypeID, to: trimmed)
    }
}
