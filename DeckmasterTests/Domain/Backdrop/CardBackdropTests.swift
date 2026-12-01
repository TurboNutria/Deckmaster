import CoreGraphics
import Testing
@testable import Deckmaster

struct CardBackdropTests {
    private let card = CGSize(width: 10, height: 14)

    @Test func oneOrTwoCardsSitInARow() {
        #expect(CardBackdrop.coverCells(count: 0, cardSize: card).isEmpty)
        #expect(CardBackdrop.coverCells(count: 1, cardSize: card) == [CGRect(x: 0, y: 0, width: 10, height: 14)])
        #expect(CardBackdrop.coverCells(count: 2, cardSize: card) == [
            CGRect(x: 0, y: 0, width: 10, height: 14),
            CGRect(x: 10, y: 0, width: 10, height: 14),
        ])
    }

    @Test func fourCardsMakeAGridAndAThirdSpansTheBottomRow() {
        let four = CardBackdrop.coverCells(count: 4, cardSize: card)
        #expect(four.last == CGRect(x: 10, y: 14, width: 10, height: 14))
        let three = CardBackdrop.coverCells(count: 3, cardSize: card)
        #expect(three.count == 3)
        #expect(three.last == CGRect(x: 0, y: 14, width: 20, height: 14))
    }
}
