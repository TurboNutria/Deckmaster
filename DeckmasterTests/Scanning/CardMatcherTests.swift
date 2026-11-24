import DeckmasterDomain
import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardMatcherTests {
    private let matcher: CardMatcher

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        Self.insertSet("me06", code: "DLR", official: 103, released: 2, into: context)
        Self.insertSet("sv02", code: "PAL", official: 193, released: 1, into: context)
        Self.insertSet("swsh9", code: "BRS", official: 172, released: 0, into: context)
        Self.insertSet("old", code: nil, official: 193, released: -1, into: context)
        context.insert(CatalogCard(cardID: "me06-003", setID: "me06", localID: "003", name: "Masquerain", sortIndex: 2))
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 184))
        context.insert(CatalogCard(cardID: "old-185", setID: "old", localID: "185", name: "Something Else", sortIndex: 184))
        try context.save()
        matcher = CardMatcher(modelContainer: container)
    }

    @Test func codeAndNumberIsExact() async throws {
        let match = try await matcher.match(.parse(["J DLR EN 003/103"]))
        #expect(match?.card.cardID == "me06-003")
        #expect(match?.isExact == true)
    }

    @Test func withoutCodeTheNameChoosesAmongSetsOfTheSameSize() async throws {
        let match = try await matcher.match(.parse(["Iono", "185/193"]))
        #expect(match?.card.cardID == "sv02-185")
        #expect(match?.isExact == false)
    }

    @Test func aMisreadCodeFallsBackToNumberAndName() async throws {
        let match = try await matcher.match(.parse(["Iono", "G PAI EN 185/193"]))
        #expect(match?.card.cardID == "sv02-185")
    }

    @Test func aNumberWithoutAMatchingNameIsNotEnough() async throws {
        #expect(try await matcher.match(.parse(["Boss's Orders", "185/193"])) == nil)
    }

    @Test func nothingReadMatchesNothing() async throws {
        #expect(try await matcher.match(.parse(["HP 110"])) == nil)
    }

    private static func insertSet(_ id: String, code: String?, official: Int, released days: Double, into context: ModelContext) {
        let set = CatalogSet(setID: id, name: id)
        set.ptcglCode = code
        set.officialCardCount = official
        set.releaseDate = Date(timeIntervalSince1970: days * 86_400 * 365)
        context.insert(set)
    }
}
