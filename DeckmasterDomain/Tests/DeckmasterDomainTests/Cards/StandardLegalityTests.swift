import Foundation
import Testing
@testable import DeckmasterDomain

struct StandardLegalityTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let day: TimeInterval = 86_400

    @Test func trustsALegalVerdict() {
        #expect(StandardLegality.resolve(isLegal: true, regulationMark: "J", setReleaseDate: nil, now: now) == .legal)
    }

    @Test func aRotatedCardIsNotLegal() {
        let released = now.addingTimeInterval(-900 * day)
        #expect(StandardLegality.resolve(isLegal: false, regulationMark: "G", setReleaseDate: released, now: now) == .notLegal)
    }

    @Test func aNewCardWithoutMarkIsNotConfirmed() {
        let released = now.addingTimeInterval(-18 * day)
        #expect(StandardLegality.resolve(isLegal: false, regulationMark: nil, setReleaseDate: released, now: now) == .notConfirmed)
    }

    @Test func anOldCardWithoutMarkIsNotLegal() {
        let released = now.addingTimeInterval(-3000 * day)
        #expect(StandardLegality.resolve(isLegal: false, regulationMark: nil, setReleaseDate: released, now: now) == .notLegal)
    }

    @Test func noDataIsNotConfirmed() {
        #expect(StandardLegality.resolve(isLegal: nil, regulationMark: nil, setReleaseDate: nil, now: now) == .notConfirmed)
    }
}
