import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardDeckUsageTests {
    @Test func countsTheCurrentListsOfDecksThatAreNotArchived() throws {
        let context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        let play = SwiftDataPlayRepository(context: context)
        let dragapult = try decks.createDeck(name: "Dragapult", format: .standard, cards: [.trainer("Iono", 2, id: "sv02-185")])
        // A match freezes v1, so the new list goes to v2 with 3 Iono in two printings.
        try play.logMatch(MatchDraft(date: .now, result: .win, deckID: dragapult))
        try decks.saveList([.trainer("Iono", 2, id: "sv02-185"), .trainer("Iono", 1, id: "sv04.5-080")], deckID: dragapult)
        try decks.createDeck(name: "Charizard", format: .standard, cards: [.trainer("Iono", 4, id: "sv02-185")])
        let old = try decks.createDeck(name: "Archived", format: .standard, cards: [.trainer("Iono", 4, id: "sv02-185")])
        try decks.setArchived(true, deckID: old)

        let usages = CardDeckUsage.usages(of: try context.fetch(FetchDescriptor<DeckCard>()))

        #expect(usages.map(\.name) == ["Charizard", "Dragapult"])
        #expect(usages.map(\.copies) == [4, 3], "v1's 2 copies don't count; both printings do")
    }
}
