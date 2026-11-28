import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CreateDeckUseCaseTests {
    private let context: ModelContext
    private let useCase: CreateDeckUseCase

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        useCase = CreateDeckUseCase(decks: SwiftDataDeckRepository(context: context))
    }

    @Test func anImportedDeckKeepsTheListsSectionUntilDetailsArrive() throws {
        let id = try useCase.execute(name: nil, fallbackName: "New deck", format: .standard, lines: [
            line(4, "Dreepy", section: .pokemon, entry: DeckEntry(cardID: "sv06-128", name: "Dreepy", count: 4)),
            line(2, "Dragapult ex", section: .pokemon, entry: DeckEntry(cardID: "sv06-130", name: "Dragapult ex", count: 2)),
            line(1, "Not A Card", section: .trainer, entry: nil),
        ])

        let deck = try fetch(id)
        #expect(deck.name == "Dragapult ex", "Named after the hero card")
        #expect(deck.heroCardID == "sv06-130")
        let cards = try #require(deck.currentVersion?.sortedCards)
        #expect(cards.map(\.cardID) == ["sv06-128", "sv06-130"], "Lines not found are left out")
        #expect(cards.map(\.section) == [.pokemon, .pokemon])
    }

    @Test func aGivenNameWins() throws {
        let id = try useCase.execute(name: "Pult", fallbackName: "New deck", format: .expanded, lines: [
            line(2, "Dragapult ex", section: .pokemon, entry: DeckEntry(cardID: "sv06-130", name: "Dragapult ex", count: 2)),
        ])
        #expect(try fetch(id).name == "Pult")
        #expect(try fetch(id).format == .expanded)
    }

    @Test func withoutPokemonTheFallbackNameIsUsed() throws {
        let id = try useCase.execute(name: nil, fallbackName: "New deck", format: .standard, lines: [
            line(4, "Iono", section: .trainer, entry: .trainer("Iono", 4)),
        ])
        #expect(try fetch(id).name == "New deck")
        #expect(try fetch(id).heroCardID == nil)
    }

    @Test func anEmptyDeckHasAnEmptyFirstVersion() throws {
        let id = try useCase.execute(name: "Draft", format: .standard)
        #expect(try fetch(id).currentVersion?.cards?.isEmpty == true)
    }

    private func line(_ count: Int, _ name: String, section: CardCategory, entry: DeckEntry?) -> ResolvedDeckLine {
        ResolvedDeckLine(
            line: DeckListEntry(count: count, name: name, reference: nil, section: section),
            match: entry == nil ? .notFound : .exact,
            entry: entry
        )
    }

    private func fetch(_ id: UUID) throws -> Deck {
        try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
    }
}
