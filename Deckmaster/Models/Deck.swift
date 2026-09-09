import Foundation
import SwiftData

/// A constructed deck, matching the deck detail screen in the sketch.
@Model
final class Deck {
    #Index<Deck>([\.updatedAt], [\.name])

    var name: String = ""

    /// TCGdex card id whose art is used as the `MON` layer of the hero header.
    var heroCardID: String?

    /// Optional override for the `BACKGROUND` layer the `MON` art blends over.
    /// When nil the UI derives one from the hero card's type.
    var backgroundHex: String?

    var wins: Int = 0
    var losses: Int = 0

    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now

    @Relationship(deleteRule: .cascade, inverse: \DeckEntry.deck)
    var entries: [DeckEntry]?

    /// Deleting a deck must not erase tournament history, so this nullifies.
    @Relationship(deleteRule: .nullify, inverse: \Tournament.deck)
    var tournaments: [Tournament]?

    /// Total cards including duplicates — the "nº de cartas" figure in the header.
    var cardCount: Int {
        entries?.reduce(0) { $0 + $1.quantity } ?? 0
    }

    /// Distinct cards, ignoring copies.
    var uniqueCardCount: Int {
        entries?.count ?? 0
    }

    init(
        name: String,
        heroCardID: String? = nil,
        backgroundHex: String? = nil,
        wins: Int = 0,
        losses: Int = 0
    ) {
        self.name = name
        self.heroCardID = heroCardID
        self.backgroundHex = backgroundHex
        self.wins = wins
        self.losses = losses
        self.createdAt = .now
        self.updatedAt = .now
        self.entries = []
        self.tournaments = []
    }
}

/// One card slot in a deck. A deck holds up to four copies of most cards, so
/// quantity lives here rather than repeating the entry.
@Model
final class DeckEntry {
    #Index<DeckEntry>([\.cardID])

    var cardID: String = ""
    var quantity: Int = 1

    var deck: Deck?

    init(cardID: String, quantity: Int = 1) {
        self.cardID = cardID
        self.quantity = quantity
    }
}
