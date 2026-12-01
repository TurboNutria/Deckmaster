import Testing
@testable import Deckmaster

struct ProxyPrintListTests {
    private let cards = [
        ProxyCard(cardID: "dreepy", name: "Dreepy", count: 4, owned: 1, imageBaseURL: nil),
        ProxyCard(cardID: "iono", name: "Iono", count: 2, owned: 2, imageBaseURL: nil),
        ProxyCard(cardID: "candy", name: "Rare Candy", count: 1, owned: 0, imageBaseURL: nil),
    ]

    @Test func onlyTheMissingCopiesInDeckOrder() {
        #expect(ProxyPrintList.copies(of: cards, onlyMissing: true).map(\.cardID) == ["dreepy", "dreepy", "dreepy", "candy"])
    }

    @Test func theWholeDeckPrintsEveryCopy() {
        #expect(ProxyPrintList.copies(of: cards, onlyMissing: false).count == 7)
    }
}
