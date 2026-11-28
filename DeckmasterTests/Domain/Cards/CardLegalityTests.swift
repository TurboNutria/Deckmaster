import Foundation
import Testing
@testable import Deckmaster

struct CardLegalityTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let day: TimeInterval = 86_400

    @Test func trustsALegalVerdict() {
        #expect(CardLegality.resolve(isLegal: true, regulationMark: "J", setReleaseDate: nil, now: now) == .legal)
    }

    @Test func aRotatedCardIsNotLegal() {
        let released = now.addingTimeInterval(-900 * day)
        #expect(CardLegality.resolve(isLegal: false, regulationMark: "G", setReleaseDate: released, now: now) == .notLegal)
    }

    @Test func aNewCardWithoutMarkIsNotConfirmed() {
        let released = now.addingTimeInterval(-18 * day)
        #expect(CardLegality.resolve(isLegal: false, regulationMark: nil, setReleaseDate: released, now: now) == .notConfirmed)
    }

    @Test func anOldCardWithoutMarkIsNotLegal() {
        let released = now.addingTimeInterval(-3000 * day)
        #expect(CardLegality.resolve(isLegal: false, regulationMark: nil, setReleaseDate: released, now: now) == .notLegal)
    }

    @Test func noDataIsNotConfirmed() {
        #expect(CardLegality.resolve(isLegal: nil, regulationMark: nil, setReleaseDate: nil, now: now) == .notConfirmed)
    }
}
