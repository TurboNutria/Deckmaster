import Foundation

/// A custom archetype, for decks and rivals Limitless doesn't name.
struct CreateArchetypeUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    /// Returns the new archetype's id, or nil for an empty name.
    func execute(name: String, iconCardID: String?) throws -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return try decks.createArchetype(name: trimmed, iconCardID: iconCardID)
    }
}
