import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct EditDeckListViewModelTests {
    private let context: ModelContext
    private let deckID: UUID
    private let viewModel: EditDeckListViewModel
    private let list: [DeckEntry] = [.pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 4, id: "sv02-185")]

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        deckID = try decks.createDeck(name: "Dragapult", format: .standard, cards: list)
        viewModel = EditDeckListViewModel(deckID: deckID, entries: list, format: .standard, hasMatches: false, saveDeckList: SaveDeckListUseCase(decks: decks))
    }

    @Test func changesStayInTheDraftUntilSaved() throws {
        viewModel.setCount(2, of: "sv02-185")
        viewModel.add(PickedCard(entry: .trainer("Boss's Orders", 1, id: "me01-114"), printing: PrintingReference(setCode: "MEG", number: "114"), imageBaseURL: nil))

        #expect(viewModel.hasChanges)
        #expect(viewModel.draft.cardCount == 7)
        #expect(try storedCounts() == [4, 4])

        #expect(viewModel.save())
        #expect(try storedCounts() == [4, 2, 1])
    }

    @Test func sectionsFollowTheCategoryOrder() {
        viewModel.add(PickedCard(entry: .basicEnergy("Psychic Energy", 1, id: "sve-5"), printing: PrintingReference(setCode: "SVE", number: "5"), imageBaseURL: nil))
        #expect(viewModel.sections.map(\.category) == [.pokemon, .trainer, .energy])
    }

    @Test func copiesAreCapped() {
        viewModel.setCount(99, of: "sv02-185")
        #expect(viewModel.draft.count(of: "sv02-185") == viewModel.maxCopies)
    }

    @Test func withoutChangesNothingIsSaved() throws {
        #expect(!viewModel.hasChanges)
        #expect(viewModel.save())
        #expect(try storedCounts() == [4, 4])
    }

    private func storedCounts() throws -> [Int] {
        let id = deckID
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        return deck.currentVersion?.sortedCards.map(\.count) ?? []
    }
}
