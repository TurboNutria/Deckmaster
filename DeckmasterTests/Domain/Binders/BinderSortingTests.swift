import Foundation
import Testing
@testable import Deckmaster

struct BinderSortingTests {
    @Test func oldestSetFirstThenPrintedNumber() {
        let slots = [
            BinderSlot(cardID: "new-1", setID: "new"),
            BinderSlot(cardID: "old-TG05", setID: "old"),
            BinderSlot(cardID: "old-10", setID: "old"),
            BinderSlot(cardID: "old-2", setID: "old"),
            BinderSlot(cardID: "old-10a", setID: "old"),
            BinderSlot(cardID: "unknown-1", setID: "unknown"),
        ]
        let dates = ["old": Date(timeIntervalSince1970: 0), "new": Date(timeIntervalSince1970: 1_000)]

        let sorted = BinderSorting.bySetAndNumber(slots, releaseDates: dates)

        #expect(sorted.map(\.cardID) == ["old-2", "old-10", "old-10a", "old-TG05", "new-1", "unknown-1"])
    }
}
