import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct DeckCardEntryTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func takesTraitsAndLegalityFromTheCatalog() {
        let card = catalogCard("sv05-157", name: "Prime Catcher", category: .trainer)
        card.rarity = "ACE SPEC Rare"
        card.regulationMark = "H"
        card.isStandardLegal = true
        card.isExpandedLegal = true
        card.functionalKey = FunctionalKey.trainer(name: "Prime Catcher").rawValue

        let entry = deckCard("sv05-157", name: "Prime Catcher").entry(catalogCard: card, setReleaseDate: nil, now: now)

        #expect(entry.category == .trainer)
        #expect(entry.traits == .aceSpec)
        #expect(entry.standardLegality == .legal)
        #expect(entry.functionalKey == .trainer(name: "Prime Catcher"))
    }

    @Test func withoutDetailsTheCategoryIsUnknown() {
        let row = deckCard("sve-5", name: "Psychic Energy")
        row.section = .energy

        let entry = row.entry(catalogCard: nil, setReleaseDate: nil, now: now)

        #expect(!entry.hasDetails)
        #expect(entry.traits == .basicEnergy)
        #expect(entry.standardLegality == .notConfirmed)
        #expect(row.listEntry.category == .energy, "The copied section still sorts the list")
    }

    private func catalogCard(_ id: String, name: String, category: CardCategory) -> CatalogCard {
        let card = CatalogCard(cardID: id, setID: "set", localID: "1", name: name, sortIndex: 0)
        card.categoryRaw = category.rawValue
        context.insert(card)
        return card
    }

    private func deckCard(_ id: String, name: String) -> DeckCard {
        let row = DeckCard(cardID: id, name: name, count: 1, position: 0)
        context.insert(row)
        return row
    }
}
