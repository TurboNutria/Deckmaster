import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataPlayRepositoryTests {
    private let context: ModelContext
    private let decks: SwiftDataDeckRepository
    private let repository: SwiftDataPlayRepository
    private let day = Date(timeIntervalSince1970: 1_000_000)
    private let list: [DeckEntry] = [.pokemon("Zekrom", 4, id: "sv10-1"), .trainer("Iono", 4, id: "sv02-185")]

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        decks = SwiftDataDeckRepository(context: context)
        repository = SwiftDataPlayRepository(context: context)
    }

    // MARK: Matches

    @Test func aMatchPlaysTheDecksCurrentVersionAndCopiesItsName() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)

        let id = try repository.logMatch(MatchDraft(
            date: day, result: .win, games: [GameRecord(.win, wentFirst: true)],
            opponentArchetypeID: "dragapult-ex", opponentArchetypeName: "Dragapult ex", deckID: deckID
        ))

        let match = try fetchMatch(id)
        #expect(match.version?.number == 1)
        #expect(match.deckID == deckID)
        #expect(match.deckName == "Zekrom")
        #expect(match.opponentArchetypeName == "Dragapult ex")
        #expect(match.games == [GameRecord(.win, wentFirst: true)])
        #expect(try fetchDeck(deckID).lastPlayedAt == day)
    }

    @Test func aMatchCanPlayAnOlderVersion() throws {
        let deckID = try playedDeckOnVersionTwo()
        let id = try repository.logMatch(MatchDraft(date: day, result: .loss, deckID: deckID, versionNumber: 1))
        #expect(try fetchMatch(id).version?.number == 1)
    }

    @Test func aMissingVersionIsAnError() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        #expect(throws: PlayRepositoryError.versionNotFound) {
            try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID, versionNumber: 7))
        }
    }

    @Test func aMatchWithoutADeckIsAllowed() throws {
        let id = try repository.logMatch(MatchDraft(date: day, result: .tie))
        #expect(try fetchMatch(id).version == nil)
        #expect(try fetchMatch(id).deckName == "")
    }

    @Test func lastPlayedFollowsTheNewestMatchThroughEditsAndDeletes() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let older = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        let newer = try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(2)), result: .win, deckID: deckID))
        #expect(try fetchDeck(deckID).lastPlayedAt == day.addingTimeInterval(.days(2)))

        try repository.deleteMatch(matchID: newer)
        #expect(try fetchDeck(deckID).lastPlayedAt == day)

        try repository.deleteMatch(matchID: older)
        #expect(try fetchDeck(deckID).lastPlayedAt == nil)
    }

    @Test func movingAMatchToAnotherDeckRedatesBoth() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        let id = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: zekrom))

        try repository.updateMatch(MatchDraft(date: day, result: .win, deckID: lucario), matchID: id)

        #expect(try fetchMatch(id).deckName == "Mega Lucario")
        #expect(try fetchDeck(zekrom).lastPlayedAt == nil)
        #expect(try fetchDeck(lucario).lastPlayedAt == day)
    }

    @Test func editingAMatchOfADeletedDeckKeepsItsCopiedDeck() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let id = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        try decks.deleteDeck(deckID: deckID)

        try repository.updateMatch(MatchDraft(date: day, result: .loss, notes: "Misplayed", deckID: deckID), matchID: id)

        let match = try fetchMatch(id)
        #expect(match.result == .loss)
        #expect(match.deckName == "Zekrom")
        #expect(match.deckID == deckID)
    }

    @Test func aDeletedMatchIsNotFound() throws {
        let id = try repository.logMatch(MatchDraft(date: day, result: .win))
        try repository.deleteMatch(matchID: id)
        #expect(throws: PlayRepositoryError.matchNotFound) { try repository.deleteMatch(matchID: id) }
    }

    // MARK: Tournaments

    @Test func aRoundPlaysTheTournamentsDeckWhateverTheDraftSays() throws {
        let zekrom = try playedDeckOnVersionTwo()
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        let tournamentID = try repository.createTournament(TournamentDraft(name: "League Cup", date: day, category: .leagueCup, deckID: zekrom, versionNumber: 1))

        let id = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: lucario, tournamentID: tournamentID, round: 1))

        let match = try fetchMatch(id)
        #expect(match.tournament?.uuid == tournamentID)
        #expect(match.round == 1)
        #expect(match.deckName == "Zekrom")
        #expect(match.version?.number == 1)
        #expect(try repository.roundNumbers(tournamentID: tournamentID) == [1])
    }

    @Test func changingTheTournamentsDeckMovesItsRounds() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        let tournamentID = try repository.createTournament(TournamentDraft(name: "League Cup", date: day, category: .leagueCup, deckID: zekrom))
        let id = try repository.logMatch(MatchDraft(date: day, result: .win, tournamentID: tournamentID, round: 1))

        try repository.updateTournament(TournamentDraft(name: "League Cup", date: day, category: .leagueCup, deckID: lucario), tournamentID: tournamentID)

        #expect(try fetchMatch(id).deckName == "Mega Lucario")
        #expect(try fetchDeck(zekrom).lastPlayedAt == nil)
        #expect(try fetchDeck(lucario).lastPlayedAt == day)
    }

    @Test func anOnlineTournamentDropsItsVenue() throws {
        let venue = TournamentVenue(name: "Card Hub", city: "Madrid", latitude: 40.4, longitude: -3.7)
        let inPerson = try repository.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, venue: venue))
        let online = try repository.createTournament(TournamentDraft(name: "Online", date: day, category: .online, venue: venue))

        #expect(try fetchTournament(inPerson).venueName == "Card Hub")
        #expect(try fetchTournament(inPerson).latitude == 40.4)
        #expect(try fetchTournament(online).venueName == nil)
        #expect(try fetchTournament(online).latitude == nil)
    }

    @Test func finishingSetsPlacingAndPlayers() throws {
        let id = try repository.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup))
        #expect(try !fetchTournament(id).isFinished)

        try repository.finishTournament(tournamentID: id, placing: 2, playerCount: 32)

        let tournament = try fetchTournament(id)
        #expect(tournament.isFinished)
        #expect(tournament.placing == 2)
        #expect(tournament.playerCount == 32)
    }

    @Test func deletingATournamentDeletesItsRoundsAndRedatesTheDeck() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let casual = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        let tournamentID = try repository.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: deckID))
        try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(1)), result: .win, tournamentID: tournamentID, round: 1))

        try repository.deleteTournament(tournamentID: tournamentID)

        #expect(try context.fetch(FetchDescriptor<Match>()).map(\.uuid) == [casual])
        #expect(try fetchDeck(deckID).lastPlayedAt == day)
    }

    @Test func theLastPlayedDeckIsTheNewestMatchs() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        #expect(try repository.lastPlayedDeckID() == nil)

        try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(1)), result: .win, deckID: lucario))
        try repository.logMatch(MatchDraft(date: day, result: .win, deckID: zekrom))
        try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(3)), result: .win))

        #expect(try repository.lastPlayedDeckID() == lucario)
    }

    // MARK: Helpers

    /// A deck whose version 1 has a match, edited into version 2.
    private func playedDeckOnVersionTwo() throws -> UUID {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        try decks.saveList(list + [.trainer("Arven", 1, id: "sv01-166")], deckID: deckID)
        #expect(try fetchDeck(deckID).currentVersion?.number == 2)
        return deckID
    }

    private func fetchMatch(_ uuid: UUID) throws -> Match {
        try #require(try context.fetch(FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == uuid })).first)
    }

    private func fetchTournament(_ uuid: UUID) throws -> Tournament {
        try #require(try context.fetch(FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == uuid })).first)
    }

    private func fetchDeck(_ uuid: UUID) throws -> Deck {
        try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == uuid })).first)
    }
}
