import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct QuickLogViewModelTests {
    private let context: ModelContext
    private let dependencies: AppDependencies
    private let viewModel: QuickLogViewModel
    private let zekrom: UUID
    private let lucario: UUID
    private let list: [DeckEntry] = [.pokemon("Zekrom", 4, id: "sv10-1")]

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        dependencies = AppDependencies(modelContainer: container, limitless: FakeLimitlessClient(), defaults: UserDefaults(suiteName: UUID().uuidString)!)
        context = container.mainContext
        viewModel = QuickLogViewModel(dependencies: dependencies)
        zekrom = try dependencies.decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        lucario = try dependencies.decks.createDeck(name: "Lucario", format: .standard, cards: list)
    }

    @Test func itStartsOnTheLastDeckPlayed() throws {
        try dependencies.play.logMatch(MatchDraft(date: .now, result: .loss, deckID: lucario))

        viewModel.refresh(deckIDs: [zekrom, lucario])

        #expect(viewModel.deckID == lucario)
    }

    @Test func aDeckThatIsGoneFallsBackToTheFirstOffered() {
        viewModel.selectDeck(UUID())

        viewModel.refresh(deckIDs: [zekrom, lucario])

        #expect(viewModel.deckID == zekrom)
    }

    @Test func aDeckWithATestingSessionDefaultsToIt() throws {
        let session = try dependencies.play.createTestingSession(TestingSessionDraft(name: "Testing", date: .now, deckID: lucario))

        viewModel.selectDeck(lucario)

        #expect(viewModel.destination == .testing(TestingSessionReference(id: session, name: "Testing")))
        viewModel.selectDeck(zekrom)
        #expect(viewModel.destination == .casual)
    }

    @Test func loggingSavesAndStartsTheNextGameBlank() throws {
        viewModel.selectDeck(zekrom)
        viewModel.opponent = ArchetypeChoice(id: "dragapult-ex", name: "Dragapult")
        viewModel.wentFirst = true

        viewModel.log(.win)

        let confirmation = try #require(viewModel.confirmation)
        #expect(confirmation.result == .win)
        #expect(confirmation.deckID == zekrom)
        #expect(viewModel.opponent == nil)
        #expect(viewModel.wentFirst == nil)
        #expect(viewModel.deckID == zekrom, "The deck stays for the next game")
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 1)
    }

    @Test func undoDeletesTheMatch() throws {
        viewModel.selectDeck(zekrom)
        viewModel.log(.loss)

        viewModel.undo()

        #expect(viewModel.confirmation == nil)
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 0)
    }
}
