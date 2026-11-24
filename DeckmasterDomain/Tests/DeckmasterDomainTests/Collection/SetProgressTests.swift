import Foundation
import Testing
@testable import DeckmasterDomain

struct SetProgressTests {
    private let day: TimeInterval = 86_400

    @Test func countsDistinctPrintingsAcrossVariants() {
        let owned = [
            entry("sv02-185", "sv02", at: 1),
            entry("sv02-185", "sv02", at: 2),
            entry("sv02-001", "sv02", at: 3),
        ]
        let progress = SetProgress.inProgress(owned: owned, totals: ["sv02": 279], limit: 5)

        #expect(progress.map(\.ownedCards) == [2])
        #expect(progress.first?.lastAdded == date(3))
    }

    @Test func mostRecentlyAddedToComesFirstAndIsCapped() {
        let owned = (1...7).map { entry("set\($0)-001", "set\($0)", at: Double($0)) }
        let totals = Dictionary(uniqueKeysWithValues: (1...7).map { ("set\($0)", 100) })

        let progress = SetProgress.inProgress(owned: owned, totals: totals, limit: 5)

        #expect(progress.map(\.setID) == ["set7", "set6", "set5", "set4", "set3"])
    }

    @Test func completeAndUnknownSetsAreLeftOut() {
        let owned = [entry("tiny-001", "tiny", at: 1), entry("gone-001", "gone", at: 2), entry("sv02-001", "sv02", at: 3)]

        let progress = SetProgress.inProgress(owned: owned, totals: ["tiny": 1, "sv02": 279], limit: 5)

        #expect(progress.map(\.setID) == ["sv02"])
    }

    @Test func fractionNeverExceedsOne() {
        let progress = SetProgress(setID: "x", ownedCards: 5, totalCards: 4, lastAdded: .now)
        #expect(progress.fraction == 1)
    }

    private func entry(_ cardID: String, _ setID: String, at days: Double) -> SetProgress.Entry {
        SetProgress.Entry(cardID: cardID, setID: setID, addedAt: date(days))
    }

    private func date(_ days: Double) -> Date {
        Date(timeIntervalSince1970: days * day)
    }
}
