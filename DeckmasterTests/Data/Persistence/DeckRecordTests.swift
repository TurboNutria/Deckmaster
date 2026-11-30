import Foundation
import SwiftData
import Testing
@testable import Deckmaster

/// A deck's matches and record gather every version's matches.
struct DeckRecordTests {
    @Test func everyVersionCounts() throws {
        let context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        let play = SwiftDataPlayRepository(context: context)
        let list: [DeckEntry] = [.pokemon("Zekrom", 4, id: "sv10-1")]
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let day = Date(timeIntervalSince1970: 1_000_000)

        try play.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        try decks.saveList(list + [.trainer("Iono", 4, id: "sv02-185")], deckID: deckID)
        try play.logMatch(MatchDraft(date: day.addingTimeInterval(60), result: .loss, deckID: deckID))
        try play.logMatch(MatchDraft(date: day, result: .tie))

        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        #expect(deck.versions?.count == 2)
        #expect(deck.record == WinLossRecord(wins: 1, losses: 1))
        #expect(Set(deck.matches.compactMap(\.summary.versionNumber)) == [1, 2])
        #expect(deck.matches.allSatisfy { $0.summary.kind == .casual })
    }

    @Test func testingMatchesStayOutOfTheRecord() throws {
        let context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        let play = SwiftDataPlayRepository(context: context)
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: [.pokemon("Zekrom", 4, id: "sv10-1")])
        let day = Date(timeIntervalSince1970: 1_000_000)
        let sessionID = try play.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: deckID))

        try play.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        try play.logMatch(MatchDraft(date: day, result: .loss, testingSessionID: sessionID))

        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        #expect(deck.matches.count == 2)
        #expect(deck.record == WinLossRecord(wins: 1))
        #expect(Set(deck.matches.map(\.summary.kind)) == [.casual, .testing])
    }
}
