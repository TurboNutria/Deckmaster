import Foundation
import Testing
@testable import DeckmasterDomain

struct SetProgressTests {
    @Test func countsDistinctMainSetCardsAcrossVariants() throws {
        let owned = [
            entry("me06-011", "me06", "011", at: 1),
            entry("me06-011", "me06", "011", at: 2),
            entry("me06-001", "me06", "001", at: 3),
            entry("me06-112", "me06", "112", at: 4),
        ]
        let progress = try #require(SetProgress.compute(owned: owned, officialCounts: ["me06": 103])["me06"])

        #expect(progress.ownedCards == 2)
        #expect(progress.officialCards == 103)
        #expect(progress.lastAdded == date(4))
    }

    @Test(arguments: [
        ("001", 103, true),
        ("103", 103, true),
        ("104", 103, false),
        ("SWSH001", 307, true),
        ("TG01", 30, true),
        ("FOUR", 100, false),
        ("000", 100, false),
    ])
    func mainSetMembership(number: String, official: Int, expected: Bool) {
        #expect(SetProgress.isInMainSet(number: number, officialCount: official) == expected)
    }

    @Test func mostRecentlyAddedToComesFirstAndIsCapped() {
        let owned = (1...7).map { entry("set\($0)-001", "set\($0)", "001", at: Double($0)) }
        let counts = Dictionary(uniqueKeysWithValues: (1...7).map { ("set\($0)", 100) })

        let progress = SetProgress.inProgress(owned: owned, officialCounts: counts, limit: 5)

        #expect(progress.map(\.setID) == ["set7", "set6", "set5", "set4", "set3"])
    }

    @Test func completeAndUnknownSetsAreNotInProgress() {
        let owned = [entry("tiny-001", "tiny", "001", at: 1), entry("gone-001", "gone", "001", at: 2), entry("sv02-001", "sv02", "001", at: 3)]

        let progress = SetProgress.inProgress(owned: owned, officialCounts: ["tiny": 1, "sv02": 193], limit: 5)

        #expect(progress.map(\.setID) == ["sv02"])
    }

    @Test func owningOnlySecretRaresIsZeroPercent() throws {
        let progress = try #require(SetProgress.compute(owned: [entry("me06-130", "me06", "130", at: 1)], officialCounts: ["me06": 103])["me06"])
        #expect(progress.fraction == 0)
        #expect(!progress.isComplete)
    }

    private func entry(_ cardID: String, _ setID: String, _ number: String, at days: Double) -> SetProgress.Entry {
        SetProgress.Entry(cardID: cardID, setID: setID, number: number, addedAt: date(days))
    }

    private func date(_ days: Double) -> Date {
        Date(timeIntervalSince1970: days * 86_400)
    }
}
