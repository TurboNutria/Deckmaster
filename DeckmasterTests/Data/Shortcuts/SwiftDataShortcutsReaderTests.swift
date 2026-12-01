import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataShortcutsReaderTests {
    private let context: ModelContext
    private let decks: SwiftDataDeckRepository
    private let play: SwiftDataPlayRepository
    private let reader: SwiftDataShortcutsReader
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        decks = SwiftDataDeckRepository(context: context)
        play = SwiftDataPlayRepository(context: context)
        reader = SwiftDataShortcutsReader(context: context)
    }

    @Test func decksLeaveArchivedOutAndPutTheLastPlayedFirst() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: [])
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .expanded, cards: [])
        let old = try decks.createDeck(name: "Old Box", format: .standard, cards: [])
        try decks.setArchived(true, deckID: old)
        try play.logMatch(MatchDraft(date: day, result: .win, deckID: lucario))
        try play.logMatch(MatchDraft(date: day.addingTimeInterval(60), result: .loss, deckID: zekrom))

        #expect(try reader.decks(matching: nil, limit: nil).map(\.name) == ["Zekrom", "Mega Lucario"])
        #expect(try reader.decks(matching: "luc", limit: nil).map(\.name) == ["Mega Lucario"])
        #expect(try reader.decks(matching: nil, limit: 1).map(\.name) == ["Zekrom"])
        #expect(try reader.decks(ids: [old]).first?.isArchived == true, "By id, archived decks still resolve")
    }

    @Test func aDeckCarriesItsArchetypeNameAndRecord() throws {
        context.insert(CachedArchetype(archetypeID: "zekrom-box", name: "Zekrom Box"))
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: [])
        var settings = DeckSettings(name: "Zekrom", format: .standard)
        settings.archetypeID = "zekrom-box"
        try decks.updateSettings(settings, deckID: zekrom)
        try play.logMatch(MatchDraft(date: day, result: .win, deckID: zekrom))

        let deck = try #require(try reader.decks(ids: [zekrom]).first)

        #expect(deck.archetypeName == "Zekrom Box")
        #expect(deck.record == WinLossRecord(wins: 1))
    }

    @Test func archetypeSuggestionsStartWithRecentOpponents() throws {
        let popular = CachedArchetype(archetypeID: "dragapult-ex", name: "Dragapult")
        popular.standardPlayerCount = 90
        let rare = CachedArchetype(archetypeID: "lost-box", name: "Lost Box")
        rare.standardPlayerCount = 3
        context.insert(popular)
        context.insert(rare)
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: [])
        try play.logMatch(MatchDraft(date: day, result: .win, opponentArchetypeID: "lost-box", opponentArchetypeName: "Lost Box", deckID: zekrom))

        #expect(try reader.archetypes(matching: nil, limit: 10).map(\.id) == ["lost-box", "dragapult-ex"])
        #expect(try reader.archetypes(matching: "drag", limit: 10).map(\.id) == ["dragapult-ex"])
        #expect(try reader.archetypes(ids: ["dragapult-ex", "gone"]).map(\.name) == ["Dragapult"])
    }
}
