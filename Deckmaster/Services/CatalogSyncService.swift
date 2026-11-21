import Foundation
import SwiftData

/// Populates the local catalog store from TCGdex.
///
/// `@ModelActor` gives this its own `ModelContext` on a background executor, so
/// bulk imports never block the main actor. Model instances must not escape:
/// callers get identifiers or plain values back, never a `@Model` object.
///
/// Sync is an upsert keyed by TCGdex id. The catalog store cannot use `#Unique`
/// (it shares a container with CloudKit-backed models), so uniqueness is
/// enforced here instead.
@ModelActor
actor CatalogSyncService {
    private var client = TCGdexClient()

    /// TCGdex series Deckmaster does not track.
    ///
    /// `tcgp` is Pokémon TCG Pocket — a separate digital game served through the
    /// same endpoints. Its cards have no physical printing, so they do not
    /// belong in a collection, a deck, or a completion percentage.
    static let excludedSeriesIDs: Set<String> = ["tcgp"]

    func setLanguage(_ language: TCGdexClient.Language) {
        client.language = language
    }

    // MARK: - Series and sets

    /// Refreshes every series and the sets inside them.
    ///
    /// Cheap enough to run at launch: roughly 20 series and a few hundred sets,
    /// metadata only. Card lists are fetched per set by ``syncCards(forSet:)``.
    func syncSeriesAndSets() async throws {
        let briefs = try await client.series()
            .filter { !Self.excludedSeriesIDs.contains($0.id) }

        try purgeExcludedSeries()

        var existingSeries = try indexedSeries()
        var existingSets = try indexedSets()

        for brief in briefs {
            let detail = try await client.series(id: brief.id)

            let series: CachedSeries
            if let found = existingSeries[detail.id] {
                series = found
                series.name = detail.name
                series.logoURL = detail.logo
                series.releaseDate = TCGdexDate.parse(detail.releaseDate)
            } else {
                series = CachedSeries(
                    seriesID: detail.id,
                    name: detail.name,
                    logoURL: detail.logo,
                    releaseDate: TCGdexDate.parse(detail.releaseDate)
                )
                modelContext.insert(series)
                existingSeries[detail.id] = series
            }

            for setBrief in detail.sets ?? [] {
                if let found = existingSets[setBrief.id] {
                    apply(setBrief, to: found)
                    found.series = series
                } else {
                    let newSet = CachedSet(setID: setBrief.id, name: setBrief.name)
                    apply(setBrief, to: newSet)
                    newSet.series = series
                    modelContext.insert(newSet)
                    existingSets[setBrief.id] = newSet
                }
            }
        }

        try modelContext.save()
    }

    /// Fetches the card list for one set. Returns the number of cards stored.
    ///
    /// Called lazily when the user opens an expansion — pulling every set's
    /// cards up front would be tens of thousands of rows for no benefit.
    @discardableResult
    func syncCards(forSet setID: String) async throws -> Int {
        let detail = try await client.set(id: setID)

        let descriptor = FetchDescriptor<CachedSet>(
            predicate: #Predicate { $0.setID == setID }
        )
        guard let cachedSet = try modelContext.fetch(descriptor).first else {
            throw SyncFailure.unknownSet(setID)
        }

        var existingCards = try indexedCards(forSet: setID)

        for brief in detail.cards ?? [] {
            if let found = existingCards[brief.id] {
                found.name = brief.name
                found.localID = brief.localId ?? found.localID
                found.imageBaseURL = brief.image ?? found.imageBaseURL
            } else {
                let card = CachedCard(
                    cardID: brief.id,
                    localID: brief.localId ?? "",
                    name: brief.name,
                    imageBaseURL: brief.image
                )
                card.set = cachedSet
                modelContext.insert(card)
                existingCards[brief.id] = card
            }
        }

        cachedSet.hasFetchedCards = true
        try modelContext.save()
        return detail.cards?.count ?? 0
    }

    /// Fills in the fields only `/cards/{id}` returns — rarity, illustrator and
    /// the variant list the card detail screen shows.
    func syncCardDetail(cardID: String) async throws {
        let detail = try await client.card(id: cardID)

        let descriptor = FetchDescriptor<CachedCard>(
            predicate: #Predicate { $0.cardID == cardID }
        )
        guard let card = try modelContext.fetch(descriptor).first else {
            throw SyncFailure.unknownCard(cardID)
        }

        card.name = detail.name
        card.localID = detail.localId ?? card.localID
        card.imageBaseURL = detail.image ?? card.imageBaseURL
        card.rarity = detail.rarity
        card.category = detail.category
        card.illustrator = detail.illustrator
        if let variants = detail.variants {
            card.availableVariantsRaw = variants.available.map(\.rawValue)
        }

        try modelContext.save()
    }

    // MARK: - Helpers

    /// Removes series in ``excludedSeriesIDs`` that an earlier sync stored.
    ///
    /// Filtering the fetch alone would leave Pokémon TCG Pocket rows behind on
    /// any install that synced before the filter existed. `CachedSeries`
    /// cascades to its sets and those to their cards, so deleting the series is
    /// enough.
    private func purgeExcludedSeries() throws {
        let excluded = Self.excludedSeriesIDs
        let descriptor = FetchDescriptor<CachedSeries>(
            predicate: #Predicate { excluded.contains($0.seriesID) }
        )
        for series in try modelContext.fetch(descriptor) {
            modelContext.delete(series)
        }
    }

    private func apply(_ brief: TCGdexSetBrief, to cachedSet: CachedSet) {
        cachedSet.name = brief.name
        cachedSet.logoURL = brief.logo
        cachedSet.symbolURL = brief.symbol
        cachedSet.releaseDate = TCGdexDate.parse(brief.releaseDate)
        cachedSet.officialCardCount = brief.cardCount?.official ?? cachedSet.officialCardCount
        cachedSet.totalCardCount = brief.cardCount?.total ?? cachedSet.totalCardCount
    }

    private func indexedSeries() throws -> [String: CachedSeries] {
        let all = try modelContext.fetch(FetchDescriptor<CachedSeries>())
        return Dictionary(all.map { ($0.seriesID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private func indexedSets() throws -> [String: CachedSet] {
        let all = try modelContext.fetch(FetchDescriptor<CachedSet>())
        return Dictionary(all.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private func indexedCards(forSet setID: String) throws -> [String: CachedCard] {
        let descriptor = FetchDescriptor<CachedCard>(
            predicate: #Predicate { $0.set?.setID == setID }
        )
        let all = try modelContext.fetch(descriptor)
        return Dictionary(all.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    enum SyncFailure: Error, LocalizedError, Sendable {
        case unknownSet(String)
        case unknownCard(String)

        var errorDescription: String? {
            switch self {
            case .unknownSet(let id):
                "No cached set with id \(id). Run syncSeriesAndSets() first."
            case .unknownCard(let id):
                "No cached card with id \(id). Sync its set first."
            }
        }
    }
}
