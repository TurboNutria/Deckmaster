import Foundation
import SwiftData

/// Reads for Siri, Shortcuts and Spotlight from the main context.
final class SwiftDataShortcutsReader: ShortcutsReading {
    private enum Constants {
        /// Matches read to find recent opponents.
        static let recentMatchWindow = 50
    }

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func decks(ids: [UUID]) throws -> [DeckSnapshot] {
        let decks = try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { ids.contains($0.uuid) }))
        return try snapshots(of: decks)
    }

    func decks(matching query: String?, limit: Int?) throws -> [DeckSnapshot] {
        let descriptor = FetchDescriptor<Deck>(
            predicate: #Predicate { !$0.isArchived },
            sortBy: [SortDescriptor(\.lastPlayedAt, order: .reverse), SortDescriptor(\.name)]
        )
        var decks = try context.fetch(descriptor)
        if let query = query?.trimmingCharacters(in: .whitespaces), !query.isEmpty {
            decks = decks.filter { $0.name.localizedStandardContains(query) }
        }
        if let limit { decks = Array(decks.prefix(limit)) }
        return try snapshots(of: decks)
    }

    func archetypes(ids: [String]) throws -> [ArchetypeChoice] {
        let custom = try context.fetch(FetchDescriptor<CustomArchetype>(predicate: #Predicate { ids.contains($0.archetypeID) }))
        let cached = try context.fetch(FetchDescriptor<CachedArchetype>(predicate: #Predicate { ids.contains($0.archetypeID) }))
        return custom.map(\.choice) + cached.map { $0.choice(in: .standard) }
    }

    func archetypes(matching query: String?, limit: Int) throws -> [ArchetypeChoice] {
        let custom = try context.fetch(FetchDescriptor<CustomArchetype>(sortBy: [SortDescriptor(\.name)])).map(\.choice)
        let cached = try context.fetch(FetchDescriptor<CachedArchetype>())
            .map { $0.choice(in: .standard) }
            .sorted { ($0.playerCount ?? 0) > ($1.playerCount ?? 0) }
        if let query = query?.trimmingCharacters(in: .whitespaces), !query.isEmpty {
            return Array((custom + cached).filter { $0.name.localizedStandardContains(query) }.prefix(limit))
        }
        var recent = FetchDescriptor<Match>(
            predicate: #Predicate { $0.opponentArchetypeID != nil },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        recent.fetchLimit = Constants.recentMatchWindow
        let byID = Dictionary((custom + cached).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var seen: Set<String> = []
        let opponents = try context.fetch(recent).compactMap { match -> ArchetypeChoice? in
            guard let id = match.opponentArchetypeID, seen.insert(id).inserted else { return nil }
            return byID[id] ?? match.opponentArchetypeName.map { ArchetypeChoice(id: id, name: $0) }
        }
        return Array((opponents + cached.filter { !seen.contains($0.id) }).prefix(limit))
    }

    func tournamentInProgress(deckID: UUID) throws -> TournamentReference? {
        var descriptor = FetchDescriptor<Tournament>(
            predicate: #Predicate { $0.deckID == deckID && !$0.isFinished },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first.map { TournamentReference(id: $0.uuid, name: $0.name) }
    }

    func testingSessionInProgress(deckID: UUID) throws -> TestingSessionReference? {
        var descriptor = FetchDescriptor<TestingSession>(
            predicate: #Predicate { $0.deckID == deckID && !$0.isFinished },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first.map { TestingSessionReference(id: $0.uuid, name: $0.name) }
    }

    private func snapshots(of decks: [Deck]) throws -> [DeckSnapshot] {
        let archetypeIDs = Array(Set(decks.compactMap(\.archetypeID)))
        let names = Dictionary(try archetypes(ids: archetypeIDs).map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
        return decks.map { deck in
            DeckSnapshot(
                id: deck.uuid,
                name: deck.name,
                format: deck.format,
                archetypeName: deck.archetypeID.flatMap { names[$0] },
                record: deck.record,
                isArchived: deck.isArchived
            )
        }
    }
}
