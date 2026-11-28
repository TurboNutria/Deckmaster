import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct DeckSettingsViewModelTests {
    private let context: ModelContext
    private let deckID: UUID
    private let viewModel: DeckSettingsViewModel

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        deckID = try decks.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-130", cards: [.pokemon("Dragapult ex", 2, id: "sv06-130")])
        viewModel = DeckSettingsViewModel(
            deckID: deckID,
            settings: DeckSettings(name: "Dragapult", format: .standard, heroCardID: "sv06-130"),
            cardIDs: ["sv06-130"],
            updateDeckSettings: UpdateDeckSettingsUseCase(decks: decks),
            createArchetype: CreateArchetypeUseCase(decks: decks)
        )
    }

    @Test func settingsAreSavedTogether() throws {
        viewModel.settings.name = "  Pult  "
        viewModel.settings.format = .expanded
        viewModel.settings.backgroundCardID = "sv06-130"

        #expect(viewModel.save())

        let deck = try deck()
        #expect(deck.name == "Pult")
        #expect(deck.format == .expanded)
        #expect(deck.backgroundCardID == "sv06-130")
    }

    @Test func anEmptyNameKeepsTheOldOne() throws {
        viewModel.settings.name = "   "
        #expect(viewModel.save())
        #expect(try deck().name == "Dragapult")
    }

    @Test func aNewArchetypeIsChosenForTheDeck() throws {
        viewModel.addArchetype(named: " Dragapult Box ")

        let archetype = try #require(try context.fetch(FetchDescriptor<CustomArchetype>()).first)
        #expect(archetype.name == "Dragapult Box")
        #expect(archetype.iconCardID == "sv06-130")
        #expect(viewModel.settings.archetypeID == archetype.archetypeID)
    }

    @Test func anArchetypeNeedsAName() throws {
        viewModel.addArchetype(named: "  ")
        #expect(try context.fetch(FetchDescriptor<CustomArchetype>()).isEmpty)
        #expect(viewModel.settings.archetypeID == nil)
    }

    private func deck() throws -> Deck {
        let id = deckID
        return try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
    }
}
