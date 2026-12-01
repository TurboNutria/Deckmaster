import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct DeckDetailViewModelTests {
    private let context: ModelContext
    private let details = FakeCardDetailsLoader()
    private let deckID: UUID
    private let viewModel: DeckDetailViewModel
    private let list: [DeckEntry] = [.pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 4, id: "sv02-185")]

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        context = ModelContext(container)
        let set = CatalogSet(setID: "sv06", name: "Twilight Masquerade")
        set.ptcglCode = "TWM"
        set.isStandardLegal = true
        context.insert(set)
        context.insert(CatalogCard(cardID: "sv06-129", setID: "sv06", localID: "129", name: "Drakloak", sortIndex: 1))
        try context.save()
        let decks = SwiftDataDeckRepository(context: context)
        deckID = try decks.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-128", cards: list)
        viewModel = DeckDetailViewModel(
            deckID: deckID,
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: details),
            saveDeckList: SaveDeckListUseCase(decks: decks),
            updateDeckSettings: UpdateDeckSettingsUseCase(decks: decks),
            setDeckArchived: SetDeckArchivedUseCase(decks: decks),
            deleteDeck: DeleteDeckUseCase(decks: decks),
            applyDeckFix: ApplyDeckFixUseCase(
                resolveDeckList: ResolveDeckListUseCase(resolver: CardResolver(modelContainer: container), cardDetails: details),
                saveDeckList: SaveDeckListUseCase(decks: decks)
            )
        )
    }

    @Test func loadsTheDeckCardsDetails() async {
        await viewModel.loadDetails(for: ["sv06-128", "sv02-185"])
        #expect(details.requests.value == [["sv06-128", "sv02-185"]])
    }

    @Test func anEmptyDeckLoadsNothing() async {
        await viewModel.loadDetails(for: [])
        #expect(details.requests.value.isEmpty)
    }

    @Test func offlineIsNotAnError() async {
        details.error.value = URLError(.notConnectedToInternet)
        await viewModel.loadDetails(for: ["sv06-128"])
        #expect(details.requests.value.count == 1)
    }

    @Test func applyingASuggestionAddsItsCopies() async throws {
        let fix = DeckFix(line: DeckListEntry(count: 3, name: "Drakloak", reference: PrintingReference(setCode: "TWM", number: "129"), section: .pokemon))

        await viewModel.apply(.staple(name: "Drakloak", listsPlaying: 9, listCount: 10, typicalCount: 3, deckCount: 0, fix: fix), to: list, format: .standard)

        #expect(try cardIDs() == ["sv06-128", "sv02-185", "sv06-129"])
        #expect(try deck().currentVersion?.sortedCards.last?.count == 3)
        #expect(viewModel.actionError == nil)
        #expect(viewModel.applyingSuggestionIDs.isEmpty)
    }

    @Test func aSuggestedCardMissingFromTheCatalogShowsAnError() async throws {
        let fix = DeckFix(line: DeckListEntry(count: 4, name: "Not A Card", reference: nil, section: .pokemon))

        await viewModel.apply(.missingPreEvolution(card: "Drakloak", evolvesFrom: "Not A Card", fix: fix), to: list, format: .standard)

        #expect(try cardIDs() == ["sv06-128", "sv02-185"])
        #expect(viewModel.actionError?.key == "error.cardNotFound.message")
    }

    @Test func removingACardSavesTheList() throws {
        viewModel.remove("sv02-185", from: list)
        #expect(try cardIDs() == ["sv06-128"])
    }

    @Test func anotherPrintingKeepsTheCopiesAndTheHero() throws {
        let picked = PickedCard(entry: .pokemon("Dreepy", 1, id: "sv08-086"), printing: PrintingReference(setCode: "SSP", number: "086"), imageBaseURL: nil)

        viewModel.replace("sv06-128", with: picked, in: list)

        #expect(try cardIDs() == ["sv08-086", "sv02-185"])
        #expect(try deck().currentVersion?.sortedCards.first?.count == 4)
        #expect(try deck().heroCardID == "sv08-086")
        #expect(viewModel.actionError == nil)
    }

    @Test func archivingCanBeUndone() throws {
        viewModel.setArchived(true)
        #expect(try deck().isArchived)
        viewModel.setArchived(false)
        #expect(try !deck().isArchived)
    }

    @Test func deletingRemovesTheDeckAndItsCards() throws {
        #expect(viewModel.delete())
        #expect(try context.fetch(FetchDescriptor<Deck>()).isEmpty)
        #expect(try context.fetch(FetchDescriptor<DeckCard>()).isEmpty)
    }

    private func deck() throws -> Deck {
        let id = deckID
        return try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
    }

    private func cardIDs() throws -> [String] {
        try deck().currentVersion?.sortedCards.map(\.cardID) ?? []
    }
}
