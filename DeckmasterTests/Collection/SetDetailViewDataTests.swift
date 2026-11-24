import DeckmasterDomain
import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SetDetailViewDataTests {
    private let context: ModelContext
    private let set: CatalogSet
    private let cards: [CatalogCard]
    private let owned: [OwnedCard]

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        set = CatalogSet(setID: "me06", name: "Delta Reign")
        set.officialCardCount = 103
        set.totalCardCount = 141
        cards = [
            CatalogCard(cardID: "me06-112", setID: "me06", localID: "112", name: "Mega Golisopod ex", sortIndex: 111),
            CatalogCard(cardID: "me06-010", setID: "me06", localID: "010", name: "Wimpod", sortIndex: 9),
            CatalogCard(cardID: "me06-011", setID: "me06", localID: "011", name: "Mega Golisopod ex", sortIndex: 10),
        ]
        let normal = OwnedCard(cardID: "me06-010", variant: .normal, quantity: 2)
        let reverse = OwnedCard(cardID: "me06-010", variant: .reverse, quantity: 1)
        owned = [normal, reverse]
        context.insert(set)
        cards.forEach(context.insert)
        owned.forEach(context.insert)
    }

    @Test func listsCardsInCollectorOrderWithOwnedCopies() {
        let data = SetDetailViewData(set: set, cards: cards, owned: owned, filter: .all)

        #expect(data.items.map(\.id) == ["me06-010", "me06-011", "me06-112"])
        #expect(data.items.map(\.quantity) == [3, 0, 0])
        #expect(data.items.map(\.printedNumber) == ["010/103", "011/103", "112/103"])
    }

    @Test(arguments: [
        (OwnershipFilter.owned, ["me06-010"]),
        (OwnershipFilter.missing, ["me06-011", "me06-112"]),
    ])
    func filtersByOwnership(filter: OwnershipFilter, expected: [String]) {
        #expect(SetDetailViewData(set: set, cards: cards, owned: owned, filter: filter).items.map(\.id) == expected)
    }

    @Test func countsSecretRares() {
        #expect(SetDetailViewData(set: set, cards: cards, owned: owned, filter: .all).secretRareCount == 38)
    }
}
