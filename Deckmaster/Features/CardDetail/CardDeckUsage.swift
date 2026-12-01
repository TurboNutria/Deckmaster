import Foundation
import SwiftData

/// The decks whose current list plays a card, or a reprint of it, and how many copies.
struct CardDeckUsage: Identifiable, Equatable {
    let id: UUID
    let name: String
    let copies: Int

    /// Archived decks and older versions are left out; by name.
    static func usages(of deckCards: [DeckCard]) -> [CardDeckUsage] {
        var copiesByDeck: [UUID: (name: String, copies: Int)] = [:]
        for card in deckCards {
            guard let version = card.version, let deck = version.deck, !deck.isArchived,
                  deck.currentVersion?.persistentModelID == version.persistentModelID
            else { continue }
            copiesByDeck[deck.uuid, default: (deck.name, .zero)].copies += card.count
        }
        return copiesByDeck
            .map { CardDeckUsage(id: $0.key, name: $0.value.name, copies: $0.value.copies) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
