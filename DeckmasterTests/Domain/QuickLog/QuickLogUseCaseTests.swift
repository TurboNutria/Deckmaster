import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct QuickLogUseCaseTests {
    private let context: ModelContext
    private let decks: SwiftDataDeckRepository
    private let play: SwiftDataPlayRepository
    private let destinations: QuickLogDestinationsUseCase
    private let logMatch: QuickLogMatchUseCase
    private let zekrom: UUID
    private let lucario: UUID
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        decks = SwiftDataDeckRepository(context: context)
        play = SwiftDataPlayRepository(context: context)
        destinations = QuickLogDestinationsUseCase(shortcuts: SwiftDataShortcutsReader(context: context))
        logMatch = QuickLogMatchUseCase(play: play)
        zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: [.pokemon("Zekrom", 4)])
        lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: [.pokemon("Riolu", 4)])
    }

    @Test func withNothingInProgressItIsCasual() throws {
        #expect(try destinations.execute(deckID: zekrom) == [.casual])
    }

    @Test func aTestingSessionComesFirstThenTheTournament() throws {
        let cup = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: zekrom))
        let session = try play.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: zekrom))

        #expect(try destinations.execute(deckID: zekrom) == [
            .testing(TestingSessionReference(id: session, name: "Testing")),
            .tournament(TournamentReference(id: cup, name: "Cup")),
            .casual,
        ])
        #expect(try destinations.execute(deckID: lucario) == [.casual], "Another deck's events don't count")
    }

    @Test func finishedEventsAreLeftOut() throws {
        try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: zekrom, isFinished: true))
        try play.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: zekrom, isFinished: true))

        #expect(try destinations.execute(deckID: zekrom) == [.casual])
    }

    @Test func aCasualGameKeepsTheOpponentAndWhoWentFirst() throws {
        let entry = QuickLogEntry(
            deckID: lucario,
            destination: .casual,
            result: .loss,
            wentFirst: false,
            opponent: ArchetypeChoice(id: "dragapult-ex", name: "Dragapult")
        )

        let matchID = try logMatch.execute(entry, now: day)

        let match = try #require(try context.fetch(FetchDescriptor<Match>()).first { $0.uuid == matchID })
        #expect(match.result == .loss)
        #expect(match.games == [GameRecord(.loss, wentFirst: false)])
        #expect(match.opponentArchetypeID == "dragapult-ex")
        #expect(match.deckID == lucario)
        #expect(match.tournament == nil)
        #expect(match.testingSession == nil)
    }

    @Test func aTournamentGameIsTheNextRound() throws {
        let cup = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: zekrom))
        try play.logMatch(MatchDraft(date: day, result: .win, tournamentID: cup, round: 1))

        let entry = QuickLogEntry(
            deckID: zekrom, destination: .tournament(TournamentReference(id: cup, name: "Cup")), result: .tie, wentFirst: nil, opponent: nil
        )
        try logMatch.execute(entry, now: day)

        #expect(try play.roundNumbers(tournamentID: cup).compactMap(\.self).sorted() == [1, 2])
    }

    @Test func aTestingGameJoinsTheSession() throws {
        let session = try play.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: zekrom))

        let entry = QuickLogEntry(
            deckID: zekrom, destination: .testing(TestingSessionReference(id: session, name: "Testing")), result: .win, wentFirst: true, opponent: nil
        )
        let matchID = try logMatch.execute(entry, now: day)

        let match = try #require(try context.fetch(FetchDescriptor<Match>()).first { $0.uuid == matchID })
        #expect(match.testingSession?.uuid == session)
        #expect(match.games == [GameRecord(.win, wentFirst: true)])
    }
}
