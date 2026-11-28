import Foundation
import SwiftData

/// Builds the archetype cache from Limitless without an API key: the full
/// archetype list needs one, but every player in a tournament's standings
/// carries their deck's archetype.
///
/// It reads the standings of the busiest recent tournaments in each format
/// and counts players per archetype. An archetype that stops showing up keeps
/// its row with a count of zero, so old matches still find their name.
actor ArchetypeIndexer: ModelActor {
    nonisolated enum Constants {
        static let tournamentsListed = 50
        /// About 14 requests a refresh, well inside 50 every 5 minutes.
        static let standingsRead: [GameFormat: Int] = [.standard: 8, .expanded: 4]
        /// Limitless files decks it couldn't place under this id.
        static let unplacedDeckID = "other"
        static let maxConcurrentRequests = 3
    }

    private struct Sighting {
        var name: String
        var icons: [String]
        var players = 0
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let client: any LimitlessFetching
    private let now: @Sendable () -> Date

    init(modelContainer: ModelContainer, client: any LimitlessFetching, now: @escaping @Sendable () -> Date = { .now }) {
        self.modelContainer = modelContainer
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(modelContainer))
        self.client = client
        self.now = now
    }

    func indexArchetypes() async throws {
        let client = client
        var seen: [GameFormat: [String: Sighting]] = [:]
        for format in GameFormat.allCases {
            let listed = try await client.tournaments(format: format, limit: Constants.tournamentsListed)
            let busiest = listed
                .sorted { ($0.players ?? 0) > ($1.players ?? 0) }
                .prefix(Constants.standingsRead[format] ?? 0)
                .map(\.id)
            var sightings: [String: Sighting] = [:]
            try await forEachConcurrently(busiest, limit: Constants.maxConcurrentRequests) { id in
                try await client.standings(tournamentID: id)
            } handle: { standings in
                for case let deck? in standings.map(\.deck) where deck.id != Constants.unplacedDeckID {
                    sightings[deck.id, default: Sighting(name: deck.name, icons: deck.icons ?? [])].players += 1
                }
            }
            seen[format] = sightings
        }
        // Nothing read at all means the API changed or failed quietly; keep the cache as it is.
        guard seen.values.contains(where: { !$0.isEmpty }) else { return }
        try store(seen)
    }

    private func store(_ seen: [GameFormat: [String: Sighting]]) throws {
        let date = now()
        var cached = Dictionary(
            try modelContext.fetch(FetchDescriptor<CachedArchetype>()).map { ($0.archetypeID, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        for archetype in cached.values {
            archetype.standardPlayerCount = 0
            archetype.expandedPlayerCount = 0
        }
        for format in GameFormat.allCases {
            for (id, sighting) in seen[format] ?? [:] {
                let archetype = cached[id] ?? {
                    let new = CachedArchetype(archetypeID: id, name: sighting.name)
                    modelContext.insert(new)
                    cached[id] = new
                    return new
                }()
                archetype.name = sighting.name
                archetype.icons = sighting.icons
                archetype.updatedAt = date
                switch format {
                case .standard: archetype.standardPlayerCount = sighting.players
                case .expanded: archetype.expandedPlayerCount = sighting.players
                }
            }
        }
        try modelContext.save()
    }
}

extension ArchetypeIndexer: ArchetypeIndexing {}
