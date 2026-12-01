import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct LogShortcutMatchUseCaseTests {
    private let context: ModelContext
    private let decks: SwiftDataDeckRepository
    private let play: SwiftDataPlayRepository
    private let useCase: LogShortcutMatchUseCase
    private let zekrom: UUID
    private let lucario: UUID
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        decks = SwiftDataDeckRepository(context: context)
        play = SwiftDataPlayRepository(context: context)
        useCase = LogShortcutMatchUseCase(play: play, shortcuts: SwiftDataShortcutsReader(context: context))
        zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: [.pokemon("Zekrom", 4)])
        lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: [.pokemon("Riolu", 4)])
    }

    @Test func withoutADeckItPlaysTheLastOnePlayed() throws {
        try play.logMatch(MatchDraft(date: day, result: .loss, deckID: lucario))

        let logged = try useCase.execute(result: .win, deckID: nil, opponent: nil, now: day.addingTimeInterval(60))

        #expect(logged.deck.name == "Mega Lucario")
        #expect(logged.deck.record == WinLossRecord(wins: 1, losses: 1), "The record counts the new match")
        #expect(logged.tournament == nil)
    }

    @Test func theOpponentIsKeptWithItsName() throws {
        let logged = try useCase.execute(
            result: .tie, deckID: zekrom, opponent: ArchetypeChoice(id: "gardevoir-ex", name: "Gardevoir"), now: day
        )

        let match = try #require(try context.fetch(FetchDescriptor<Match>()).first { $0.uuid == logged.matchID })
        #expect(match.result == .tie)
        #expect(match.opponentArchetypeID == "gardevoir-ex")
        #expect(match.opponentArchetypeName == "Gardevoir")
        #expect(match.tournament == nil)
    }

    @Test func aTournamentInProgressTakesItAsTheNextRound() throws {
        let cup = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: zekrom))
        try play.logMatch(MatchDraft(date: day, result: .win, tournamentID: cup, round: 1))

        let logged = try useCase.execute(result: .loss, deckID: zekrom, opponent: nil, now: day)

        #expect(logged.tournament == TournamentReference(id: cup, name: "Cup"))
        #expect(logged.round == 2)
        #expect(try play.roundNumbers(tournamentID: cup).compactMap(\.self).sorted() == [1, 2])
    }

    @Test func aFinishedTournamentLeavesItCasual() throws {
        try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: zekrom, isFinished: true))

        let logged = try useCase.execute(result: .win, deckID: zekrom, opponent: nil, now: day)

        #expect(logged.tournament == nil)
        #expect(logged.round == nil)
    }

    @Test func withNoDeckAtAllItSaysSo() throws {
        #expect(throws: LogShortcutMatchError.noDeck) {
            try useCase.execute(result: .win, deckID: nil, opponent: nil, now: day)
        }
        #expect(throws: LogShortcutMatchError.noDeck) {
            try useCase.execute(result: .win, deckID: UUID(), opponent: nil, now: day)
        }
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 0)
    }
}
