import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct DecksFilterTests {
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func archivedDecksOnlyShowOnTheirOwn() {
        let active = deck(archetypeID: "custom-a")
        let archived = deck(archetypeID: "custom-a")
        archived.isArchived = true

        #expect(DecksFilter.all.includes(active))
        #expect(!DecksFilter.all.includes(archived))
        #expect(DecksFilter.archetype(id: "custom-a").includes(active))
        #expect(!DecksFilter.archetype(id: "custom-a").includes(archived))
        #expect(!DecksFilter.archetype(id: "custom-b").includes(active))
        #expect(DecksFilter.archived.includes(archived))
        #expect(!DecksFilter.archived.includes(active))
    }

    private func deck(archetypeID: String?) -> Deck {
        let deck = Deck(name: "Deck", format: .standard)
        deck.archetypeID = archetypeID
        context.insert(deck)
        return deck
    }
}
