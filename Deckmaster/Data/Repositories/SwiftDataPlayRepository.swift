import Foundation
import SwiftData

final class SwiftDataPlayRepository: PlayRepository {
    private let context: ModelContext
    private let now: () -> Date

    init(context: ModelContext, now: @escaping () -> Date = { .now }) {
        self.context = context
        self.now = now
    }

    // MARK: Matches

    func logMatch(_ draft: MatchDraft) throws -> UUID {
        let match = Match(date: draft.date, result: draft.result)
        match.createdAt = now()
        context.insert(match)
        try fill(match, with: draft)
        try saveAndRefreshLastPlayed(of: [match.deckID])
        return match.uuid
    }

    func updateMatch(_ draft: MatchDraft, matchID: UUID) throws {
        let match = try match(matchID)
        let previousDeckID = match.deckID
        try fill(match, with: draft)
        try saveAndRefreshLastPlayed(of: [previousDeckID, match.deckID])
    }

    func deleteMatch(matchID: UUID) throws {
        let match = try match(matchID)
        let deckID = match.deckID
        context.delete(match)
        try saveAndRefreshLastPlayed(of: [deckID])
    }

    // MARK: Tournaments

    func createTournament(_ draft: TournamentDraft) throws -> UUID {
        let tournament = Tournament(name: draft.name, date: draft.date, category: draft.category)
        tournament.createdAt = now()
        context.insert(tournament)
        try fill(tournament, with: draft)
        try context.save()
        return tournament.uuid
    }

    func updateTournament(_ draft: TournamentDraft, tournamentID: UUID) throws {
        let tournament = try tournament(tournamentID)
        let previousDeckID = tournament.deckID
        try fill(tournament, with: draft)
        for round in tournament.matches ?? [] {
            round.version = tournament.version
            round.deckID = tournament.deckID
            round.deckName = tournament.deckName
        }
        try saveAndRefreshLastPlayed(of: [previousDeckID, tournament.deckID])
    }

    func finishTournament(tournamentID: UUID, placing: Int?, playerCount: Int?) throws {
        let tournament = try tournament(tournamentID)
        tournament.isFinished = true
        tournament.placing = placing
        tournament.playerCount = playerCount
        try context.save()
    }

    func deleteTournament(tournamentID: UUID) throws {
        let tournament = try tournament(tournamentID)
        let deckIDs = [tournament.deckID] + (tournament.matches ?? []).map(\.deckID)
        context.delete(tournament)
        try saveAndRefreshLastPlayed(of: deckIDs)
    }

    // MARK: Reads

    func roundNumbers(tournamentID: UUID) throws -> [Int?] {
        try tournament(tournamentID).matches?.map(\.round) ?? []
    }

    func lastPlayedDeckID() throws -> UUID? {
        var descriptor = FetchDescriptor<Match>(
            predicate: #Predicate { $0.deckID != nil },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first?.deckID
    }

    // MARK: Helpers

    private func fill(_ match: Match, with draft: MatchDraft) throws {
        match.date = draft.date
        match.result = draft.result
        match.games = draft.games
        match.opponentArchetypeID = draft.opponentArchetypeID
        match.opponentArchetypeName = draft.opponentArchetypeName
        match.notes = draft.notes

        if let tournamentID = draft.tournamentID {
            let tournament = try tournament(tournamentID)
            match.tournament = tournament
            match.round = draft.round
            match.version = tournament.version
            match.deckID = tournament.deckID
            match.deckName = tournament.deckName
            return
        }
        match.tournament = nil
        match.round = nil
        // A deleted deck can't be looked up again; its copies stay as they were.
        if draft.deckID != nil, draft.deckID == match.deckID, match.version == nil { return }
        let version = try version(deckID: draft.deckID, number: draft.versionNumber)
        match.version = version
        match.deckID = version?.deck?.uuid
        match.deckName = version?.deck?.name ?? ""
    }

    private func fill(_ tournament: Tournament, with draft: TournamentDraft) throws {
        tournament.name = draft.name
        tournament.date = draft.date
        tournament.category = draft.category
        let venue = draft.category.hasVenue ? draft.venue : nil
        tournament.venueName = venue?.name
        tournament.city = venue?.city
        tournament.latitude = venue?.latitude
        tournament.longitude = venue?.longitude
        tournament.isFinished = draft.isFinished
        tournament.placing = draft.placing
        tournament.playerCount = draft.playerCount
        tournament.notes = draft.notes

        if draft.deckID != nil, draft.deckID == tournament.deckID, tournament.version == nil { return }
        let version = try version(deckID: draft.deckID, number: draft.versionNumber)
        tournament.version = version
        tournament.deckID = version?.deck?.uuid
        tournament.deckName = version?.deck?.name ?? ""
    }

    /// Nil without a deck; the current version without a number.
    private func version(deckID: UUID?, number: Int?) throws -> DeckVersion? {
        guard let deckID else { return nil }
        let deck = try deck(deckID)
        guard let number else { return deck.currentVersion }
        guard let version = deck.versions?.first(where: { $0.number == number }) else {
            throw PlayRepositoryError.versionNotFound
        }
        return version
    }

    /// Saves, then dates each deck by its newest match. Done after saving so
    /// deleted matches are already gone from the fetch.
    private func saveAndRefreshLastPlayed(of deckIDs: [UUID?]) throws {
        try context.save()
        for deckID in Set(deckIDs.compactMap(\.self)) {
            guard let deck = try? deck(deckID) else { continue }
            var descriptor = FetchDescriptor<Match>(
                predicate: #Predicate { $0.deckID == deckID },
                sortBy: [SortDescriptor(\.date, order: .reverse)]
            )
            descriptor.fetchLimit = 1
            deck.lastPlayedAt = try context.fetch(descriptor).first?.date
        }
        try context.save()
    }

    private func match(_ uuid: UUID) throws -> Match {
        var descriptor = FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let match = try context.fetch(descriptor).first else { throw PlayRepositoryError.matchNotFound }
        return match
    }

    private func tournament(_ uuid: UUID) throws -> Tournament {
        var descriptor = FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let tournament = try context.fetch(descriptor).first else { throw PlayRepositoryError.tournamentNotFound }
        return tournament
    }

    private func deck(_ uuid: UUID) throws -> Deck {
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let deck = try context.fetch(descriptor).first else { throw DeckRepositoryError.deckNotFound }
        return deck
    }
}
