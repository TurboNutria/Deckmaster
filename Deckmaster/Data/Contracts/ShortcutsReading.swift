import Foundation

/// What Siri, Shortcuts and Spotlight read. Screens keep `@Query`; this is
/// for code that runs without a view, possibly with the app never shown.
protocol ShortcutsReading {
    /// Any order; ids that no longer exist are left out.
    func decks(ids: [UUID]) throws -> [DeckSnapshot]
    /// Not archived, most recently played first. A query filters by name.
    func decks(matching query: String?, limit: Int?) throws -> [DeckSnapshot]
    /// Custom and Limitless archetypes; ids that no longer exist are left out.
    func archetypes(ids: [String]) throws -> [ArchetypeChoice]
    /// Without a query: recent opponents, then the most played Limitless ones.
    func archetypes(matching query: String?, limit: Int) throws -> [ArchetypeChoice]
    /// The latest unfinished tournament played with the deck.
    func tournamentInProgress(deckID: UUID) throws -> TournamentReference?
    /// The latest unfinished testing session with the deck.
    func testingSessionInProgress(deckID: UUID) throws -> TestingSessionReference?
}
