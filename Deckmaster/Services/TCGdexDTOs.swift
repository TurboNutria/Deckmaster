import Foundation

// Wire types for the TCGdex REST API (https://api.tcgdex.net/v2).
//
// Deliberately partial: these decode only the fields Deckmaster uses. TCGdex
// returns a good deal more per card (attacks, weaknesses, legality, pricing),
// which can be added here as screens start needing it.
//
// `releaseDate` arrives as `yyyy-MM-dd` rather than ISO-8601, so it stays a
// String on the wire and is parsed by `TCGdexDate` at the mapping boundary.

/// Card counts for a set. `official` is the numbered set — the denominator a
/// collector means by "completion" — while `total` includes secret rares.
nonisolated struct TCGdexCardCount: Codable, Sendable {
    var official: Int?
    var total: Int?
    var normal: Int?
    var holo: Int?
    var reverse: Int?
    var firstEd: Int?
}

/// A series as returned by `/series` — id and name only.
nonisolated struct TCGdexSeriesBrief: Codable, Sendable {
    var id: String
    var name: String
    var logo: String?
}

/// A series as returned by `/series/{id}`, carrying its sets.
nonisolated struct TCGdexSeriesDetail: Codable, Sendable {
    var id: String
    var name: String
    var logo: String?
    var releaseDate: String?
    var sets: [TCGdexSetBrief]?
}

/// A set as embedded in a series response or returned by `/sets`.
nonisolated struct TCGdexSetBrief: Codable, Sendable {
    var id: String
    var name: String
    var logo: String?
    var symbol: String?
    var releaseDate: String?
    var cardCount: TCGdexCardCount?
}

/// A set as returned by `/sets/{id}`, carrying its card list.
nonisolated struct TCGdexSetDetail: Codable, Sendable {
    var id: String
    var name: String
    var logo: String?
    var symbol: String?
    var releaseDate: String?
    var cardCount: TCGdexCardCount?
    var cards: [TCGdexCardBrief]?
}

/// A card as embedded in a set response — enough for a grid cell.
nonisolated struct TCGdexCardBrief: Codable, Sendable {
    var id: String
    var localId: String?
    var name: String
    var image: String?
}

/// Which variants a card was printed in.
nonisolated struct TCGdexVariants: Codable, Sendable {
    var normal: Bool?
    var holo: Bool?
    var reverse: Bool?
    var firstEdition: Bool?
    var wPromo: Bool?

    /// Maps the flag set onto our `CardVariant` cases, dropping anything false.
    nonisolated var available: [CardVariant] {
        var result: [CardVariant] = []
        if normal == true { result.append(.normal) }
        if holo == true { result.append(.holo) }
        if reverse == true { result.append(.reverse) }
        if firstEdition == true { result.append(.firstEdition) }
        if wPromo == true { result.append(.wPromo) }
        return result
    }
}

/// A card as returned by `/cards/{id}`.
nonisolated struct TCGdexCardDetail: Codable, Sendable {
    var id: String
    var localId: String?
    var name: String
    var image: String?
    var category: String?
    var rarity: String?
    var illustrator: String?
    var variants: TCGdexVariants?
    var set: TCGdexSetBrief?
}

/// Parses TCGdex's `yyyy-MM-dd` release dates.
///
/// Uses `Date.ISO8601FormatStyle` rather than `DateFormatter`: the format style
/// is `Sendable`, so it can be a shared `static let` in a nonisolated context.
nonisolated enum TCGdexDate {
    private static let strategy = Date.ISO8601FormatStyle()
        .year()
        .month()
        .day()
        .dateSeparator(.dash)

    static func parse(_ string: String?) -> Date? {
        guard let string else { return nil }
        return try? Date(string, strategy: strategy)
    }
}
