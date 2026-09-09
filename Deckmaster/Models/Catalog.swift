import Foundation
import SwiftData

// Catalog models mirror TCGdex reference data. They live in a local-only store
// (see DeckmasterStore) because the card database is large, identical for every
// user, and re-downloadable — there is no reason to push it through iCloud.
//
// They deliberately avoid `#Unique`: the store shares a container with
// CloudKit-backed models, and uniqueness constraints are unsupported there.
// `CatalogSyncService` upserts by id instead.

/// A TCGdex *series* — what the sketch calls an "era" on the collection screen.
@Model
final class CachedSeries {
    #Index<CachedSeries>([\.seriesID], [\.releaseDate])

    var seriesID: String = ""
    var name: String = ""
    var logoURL: String?
    var releaseDate: Date?

    @Relationship(deleteRule: .cascade, inverse: \CachedSet.series)
    var sets: [CachedSet]?

    init(seriesID: String, name: String, logoURL: String? = nil, releaseDate: Date? = nil) {
        self.seriesID = seriesID
        self.name = name
        self.logoURL = logoURL
        self.releaseDate = releaseDate
        self.sets = []
    }
}

/// A TCGdex *set* — an expansion. Card counts drive the completion bar.
@Model
final class CachedSet {
    #Index<CachedSet>([\.setID], [\.releaseDate])

    var setID: String = ""
    var name: String = ""
    var logoURL: String?
    var symbolURL: String?
    var releaseDate: Date?

    /// Cards in the numbered set — the denominator collectors actually use.
    var officialCardCount: Int = 0

    /// Including secret rares numbered beyond the official count.
    var totalCardCount: Int = 0

    /// Whether the full card list for this set has been fetched. Sets arrive
    /// from `/series` with metadata only; cards are pulled on demand.
    var hasFetchedCards: Bool = false

    var series: CachedSeries?

    @Relationship(deleteRule: .cascade, inverse: \CachedCard.set)
    var cards: [CachedCard]?

    init(
        setID: String,
        name: String,
        logoURL: String? = nil,
        symbolURL: String? = nil,
        releaseDate: Date? = nil,
        officialCardCount: Int = 0,
        totalCardCount: Int = 0
    ) {
        self.setID = setID
        self.name = name
        self.logoURL = logoURL
        self.symbolURL = symbolURL
        self.releaseDate = releaseDate
        self.officialCardCount = officialCardCount
        self.totalCardCount = totalCardCount
        self.cards = []
    }
}

/// A single card's reference data.
@Model
final class CachedCard {
    #Index<CachedCard>([\.cardID], [\.name], [\.rarity])

    var cardID: String = ""

    /// Number within its set, e.g. `004`. Zero-padded, so it stays a string.
    var localID: String = ""

    var name: String = ""

    /// TCGdex base image URL, without quality or extension suffix.
    /// Use ``imageURL(quality:format:)`` rather than this directly.
    var imageBaseURL: String?

    var rarity: String?
    var category: String?
    var illustrator: String?

    /// Variants this card was printed in, as ``CardVariant`` raw values.
    var availableVariantsRaw: [String] = []

    var set: CachedSet?

    var availableVariants: [CardVariant] {
        availableVariantsRaw.compactMap(CardVariant.init(rawValue:))
    }

    /// TCGdex serves images as `{base}/{quality}.{format}`; the bare base URL 404s.
    func imageURL(quality: ImageQuality = .high, format: ImageFormat = .webp) -> URL? {
        guard let imageBaseURL else { return nil }
        return URL(string: "\(imageBaseURL)/\(quality.rawValue).\(format.rawValue)")
    }

    init(
        cardID: String,
        localID: String,
        name: String,
        imageBaseURL: String? = nil,
        rarity: String? = nil,
        category: String? = nil,
        illustrator: String? = nil,
        availableVariants: [CardVariant] = []
    ) {
        self.cardID = cardID
        self.localID = localID
        self.name = name
        self.imageBaseURL = imageBaseURL
        self.rarity = rarity
        self.category = category
        self.illustrator = illustrator
        self.availableVariantsRaw = availableVariants.map(\.rawValue)
    }
}

enum ImageQuality: String, Sendable {
    case low, high
}

enum ImageFormat: String, Sendable {
    case webp, png, jpg
}
