import Foundation

/// Writes decks and custom archetypes. Screens read them with `@Query`.
/// Decks are addressed by `uuid`, which is stable across devices.
protocol DeckRepository {
    /// A new deck with its first version.
    @discardableResult
    func createDeck(name: String, format: GameFormat, heroCardID: String?, cards: [DeckEntry]) throws -> UUID
    /// Saves an edited list into the current version or a new one, as `VersioningPolicy` decides.
    /// A hero or background card in `replacements` follows its replacement;
    /// one that left the list otherwise falls back to a suggestion or none.
    @discardableResult
    func saveList(_ cards: [DeckEntry], deckID: UUID, replacements: [String: String]) throws -> VersionSaveAction
    func updateSettings(_ settings: DeckSettings, deckID: UUID) throws
    func setArchived(_ isArchived: Bool, deckID: UUID) throws
    /// Deletes the deck and its versions. Matches and tournaments keep the deck's name (M3).
    func deleteDeck(deckID: UUID) throws
    /// Returns the new archetype's id.
    @discardableResult
    func createArchetype(name: String, iconCardID: String?) throws -> String
}

extension DeckRepository {
    @discardableResult
    func saveList(_ cards: [DeckEntry], deckID: UUID) throws -> VersionSaveAction {
        try saveList(cards, deckID: deckID, replacements: [:])
    }

    @discardableResult
    func createDeck(name: String, format: GameFormat, cards: [DeckEntry]) throws -> UUID {
        try createDeck(name: name, format: format, heroCardID: nil, cards: cards)
    }
}
