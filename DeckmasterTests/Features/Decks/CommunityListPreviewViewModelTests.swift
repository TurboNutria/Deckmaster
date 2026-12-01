import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CommunityListPreviewViewModelTests {
    private let container: ModelContainer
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
            resolveDeckList: ResolveDeckListUseCase(resolver: CardResolver(modelContainer: container), cardDetails: FakeCardDetailsLoader()),
            refreshArchetypes: RefreshArchetypesUseCase(updater: ArchetypeCatalogUpdater(
                indexer: ArchetypeIndexer(modelContainer: container, client: FakeLimitlessClient()),
                defaults: .scratch
            ))
        )
    }

    @Test func showsWhatTheCollectionCoversAndWhatWasNotFound() async throws {
        let preview = try await loadedPreview()

        let data = CommunityListPreviewData(
            lines: preview.lines,
            owned: [OwnedCopies(cardID: "sv06-128", functionalKey: nil, quantity: 3)],
            format: .standard
        )

        #expect(data.cardCount == 6)
        #expect(data.missingCount == 3, "1 Dreepy and 2 Dragapult ex")
        #expect(data.notFoundCount == 1)
        let cells = data.sections.flatMap(\.cells)
        #expect(cells.map(\.id) == ["sv06-128", "sv06-130"])
        #expect(cells.map(\.owned) == [3, 0])
    }

    @Test func theDeckTakesTheArchetypeAndItsName() async throws {
        let preview = try await loadedPreview()
        let review = preview.makeReview()
        await review.load()

        let id = try #require(review.create())

        let deck = try #require(try ModelContext(container).fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        #expect(deck.archetypeID == "dragapult-ex")
        #expect(deck.name == "Dragapult")
        #expect(deck.currentVersion?.sortedCards.map(\.cardID) == ["sv06-128", "sv06-130"])
    }

    @Test func aNameTypedInNewDeckWins() async throws {
        newDeck.name = "Pult"
        let preview = try await loadedPreview()
        let review = preview.makeReview()
        await review.load()

        let id = try #require(review.create())

        let deck = try #require(try ModelContext(container).fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        #expect(deck.name == "Pult")
    }

    private func loadedPreview() async throws -> CommunityListPreviewViewModel {
        let draft = CommunityDeckListDraft(
            archetypeID: "dragapult-ex",
            format: .standard,
            tournamentID: "t1",
            tournamentName: "Cup",
            tournamentDate: .now,
            playerCount: 40,
            placing: 2,
            record: WinLossRecord(wins: 5, losses: 1),
            list: DeckList(entries: [
                DeckListEntry(count: 4, name: "Dreepy", reference: PrintingReference(setCode: "TWM", number: "128"), section: .pokemon),
                DeckListEntry(count: 2, name: "Dragapult ex", reference: PrintingReference(setCode: "TWM", number: "130"), section: .pokemon),
                DeckListEntry(count: 1, name: "Not A Card", reference: PrintingReference(setCode: "TWM", number: "999"), section: .pokemon),
            ])
        )
        let list = CachedDeckList(draft: draft, updatedAt: .now)
        let preview = newDeck.makeCommunityLists().makePreview(of: list, archetypeName: "Dragapult")
        await preview.load()
        #expect(preview.state == .loaded)
        return preview
    }
}
