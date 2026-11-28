import Foundation

nonisolated enum DeckRepositoryError: Error, Equatable {
    /// Deleted here or on another device while a screen still showed it.
    case deckNotFound
    case archetypeNotFound
}
