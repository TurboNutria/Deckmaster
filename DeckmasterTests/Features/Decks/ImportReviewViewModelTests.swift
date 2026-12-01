import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct ImportReviewViewModelTests {
    private let container: ModelContainer
    private let details = FakeCardDetailsLoader()
    private let newDeck: NewDeckViewModel

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        let set = CatalogSet(setID: "sv06", name: "Twilight Masquerade")
        set.ptcglCode = "TWM"
        set.isStandardLegal = true
        context.insert(set)
        context.insert(CatalogCard(cardID: "sv06-128", setID: "sv06", localID: "128", name: "Dreepy", sortIndex: 0))
        context.insert(CatalogCard(cardID: "sv06-130", setID: "sv06", localID: "130", name: "Dragapult ex", sortIndex: 1))
        try context.save()
        newDeck = NewDeckViewModel(
            createDeck: CreateDeckUseCase(decks: SwiftDataDeckRepository(context: ModelContext(container))),
            resolveDeckList: ResolveDeckListUseCase(resolver: CardResolver(modelContainer: container), cardDetails: details),
            refreshArchetypes: RefreshArchetypesUseCase(updater: ArchetypeCatalogUpdater(
                indexer: ArchetypeIndexer(modelContainer: container, client: FakeLimitlessClient()),
                defaults: .scratch
            ))
        )
    }

    @Test func linesAreSplitIntoMatchedAndNeedingALook() async throws {
        let review = try await loadedReview("""
        Pokémon: 7
        4 Dreepy TWM 128
        2 Dragapult ex
        1 Not A Card TWM 999
        what is this
        """)

        #expect(review.matchedLines.map(\.resolved.entry?.cardID) == ["sv06-128"])
        #expect(review.linesNeedingALook.map(\.resolved.match) == [.byName, .notFound])
        #expect(review.unreadableLines.map(\.lineNumber) == [5])
        #expect(review.cardCount == 6, "Lines not found don't count")
        #expect(review.validation.issues.contains(.cardCount(6)))
    }

    @Test func removingALineTakesItOutOfTheDeck() async throws {
        let review = try await loadedReview("4 Dreepy TWM 128\n2 Dragapult ex TWM 130\n")
        let dreepy = try #require(review.matchedLines.first)

        review.remove(dreepy)

        #expect(review.cardCount == 2)
        let id = try #require(review.create())
        let deck = try #require(try ModelContext(container).fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        #expect(deck.currentVersion?.sortedCards.map(\.cardID) == ["sv06-130"])
    }

    @Test func aCardChosenByHandCountsAsMatched() async throws {
        let review = try await loadedReview("3 Mystery Card\n")
        let line = try #require(review.linesNeedingALook.first)
        let picked = PickedCard(entry: .pokemon("Dreepy", 1, id: "sv06-128"), printing: PrintingReference(setCode: "TWM", number: "128"), imageBaseURL: nil)

        review.choose(picked, for: line)

        #expect(review.linesNeedingALook.isEmpty)
        #expect(review.matchedLines.first?.resolved.entry?.cardID == "sv06-128")
        #expect(review.cardCount == 3, "The line's count is kept")
    }

    @Test func theNameTypedInNewDeckIsUsed() async throws {
        newDeck.name = "  Pult  "
        let review = try await loadedReview("2 Dragapult ex TWM 130\n")

        let id = try #require(review.create())
        let deck = try #require(try ModelContext(container).fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        #expect(deck.name == "Pult")
    }

    @Test func offlineTheReviewStillLoads() async throws {
        details.error.value = URLError(.notConnectedToInternet)

        let review = try await loadedReview("4 Dreepy TWM 128\n")

        #expect(review.state == .loaded)
        #expect(review.validation.hasCardsWithoutDetails)
        #expect(review.canCreate)
    }

    @Test func nothingFoundCannotBeCreated() async throws {
        let review = try await loadedReview("4 Not A Card\n")
        #expect(!review.canCreate)
    }

    private func loadedReview(_ text: String) async throws -> ImportReviewViewModel {
        newDeck.pastedText = text
        try #require(newDeck.canReview)
        let review = newDeck.makeReview()
        await review.load()
        return review
    }
}
