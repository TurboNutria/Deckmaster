import CoreGraphics
import Foundation
import Testing
@testable import Deckmaster

struct ProxySheetLayoutTests {
    @Test func cardsAreRealSize() {
        let size = ProxySheetLayout.cardSize
        #expect(abs(size.width / 72 * 25.4 - 63) < 0.01)
        #expect(abs(size.height / 72 * 25.4 - 88) < 0.01)
    }

    @Test(arguments: PaperSize.allCases)
    func nineCardsFitCentredWithRoomForTheCutMarks(paper: PaperSize) {
        let layout = ProxySheetLayout(paper: paper)
        let page = CGRect(origin: .zero, size: paper.size)
        let grid = layout.grid

        #expect(page.contains(grid))
        #expect(abs(grid.midX - page.midX) < 0.01)
        #expect(abs(grid.midY - page.midY) < 0.01)
        for mark in layout.cutMarks {
            #expect(page.contains(mark.from) && page.contains(mark.to), "Every mark is on the paper")
        }
    }

    @Test func cutMarksNeverTouchACard() {
        let layout = ProxySheetLayout(paper: .letter)
        let grid = layout.grid
        for mark in layout.cutMarks {
            #expect(!grid.contains(mark.from) && !grid.contains(mark.to))
        }
        // 4 column lines and 4 row lines, each marked on both sides.
        #expect(layout.cutMarks.count == 16)
    }

    @Test func cardsGoRowByRowFromTheTopLeft() {
        let layout = ProxySheetLayout(paper: .a4)
        let first = layout.cardRect(at: 0)
        #expect(first.origin == layout.grid.origin)
        #expect(layout.cardRect(at: 1).minX == first.maxX)
        #expect(layout.cardRect(at: 3).minY == first.maxY)
        #expect(layout.cardRect(at: 8).maxX == layout.grid.maxX)
    }

    @Test func copiesSplitIntoPagesOfNine() {
        let copies = (1...20).map { ProxyCopy(cardID: "c\($0)", name: "Card \($0)", imageBaseURL: nil) }
        #expect(ProxySheetLayout.pages(of: copies).map(\.count) == [9, 9, 2])
        #expect(ProxySheetLayout.pages(of: []).isEmpty)
    }

    @Test func regionPicksThePaper() {
        #expect(PaperSize.regionDefault(Locale(identifier: "en_US")) == .letter)
        #expect(PaperSize.regionDefault(Locale(identifier: "es_ES")) == .a4)
    }
}
