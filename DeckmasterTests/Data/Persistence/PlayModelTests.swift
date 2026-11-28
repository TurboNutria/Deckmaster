import Foundation
import SwiftData
import Testing
@testable import Deckmaster

/// What deleting does to matches and tournaments, as the data model note sets out.
struct PlayModelTests {
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func gamesAreStoredWithTheMatch() throws {
        let match = Match(date: .now, result: .win)
        match.games = [GameRecord(.win, wentFirst: true), GameRecord(.loss, wentFirst: false), GameRecord(.win)]
        context.insert(match)
        try context.save()

        let fetched = try #require(try context.fetch(FetchDescriptor<Match>()).first)
        #expect(fetched.games == [GameRecord(.win, wentFirst: true), GameRecord(.loss, wentFirst: false), GameRecord(.win)])
        #expect(fetched.result == .win)
    }

    @Test func deletingADeckKeepsItsMatchesAndTournamentsWithTheCopiedName() throws {
        let deck = Deck(name: "Zekrom", format: .standard)
        let version = DeckVersion(number: 1)
        let match = Match(date: .now, result: .loss)
        let tournament = Tournament(name: "League Cup", date: .now, category: .leagueCup)
        context.insert(deck)
        context.insert(version)
        context.insert(match)
        context.insert(tournament)
        version.deck = deck
        match.version = version
        match.deckID = deck.uuid
        match.deckName = deck.name
        tournament.version = version
        tournament.deckName = deck.name
        try context.save()

        context.delete(deck)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<DeckVersion>()) == 0)
        let kept = try #require(try context.fetch(FetchDescriptor<Match>()).first)
        #expect(kept.version == nil)
        #expect(kept.deckName == "Zekrom")
        #expect(try context.fetch(FetchDescriptor<Tournament>()).first?.deckName == "Zekrom")
    }

    @Test func deletingATournamentDeletesItsRounds() throws {
        let tournament = Tournament(name: "League Cup", date: .now, category: .leagueCup)
        context.insert(tournament)
        for (round, result) in [MatchResult.win, .loss].enumerated() {
            let match = Match(date: .now, result: result)
            context.insert(match)
            match.tournament = tournament
            match.round = round + 1
        }
        try context.save()
        #expect(tournament.record == WinLossRecord(wins: 1, losses: 1))

        context.delete(tournament)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 0)
    }

    @Test func aTournamentStartsInProgress() {
        #expect(!Tournament(name: "League Challenge", date: .now, category: .leagueChallenge).isFinished)
    }
}
