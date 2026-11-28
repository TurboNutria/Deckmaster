import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct ArchetypePickerViewModelTests {
    private let context: ModelContext
    private let viewModel: ArchetypePickerViewModel

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        context = ModelContext(container)
        let decks = SwiftDataDeckRepository(context: context)
        viewModel = ArchetypePickerViewModel(
            createArchetype: CreateArchetypeUseCase(decks: decks),
            refreshArchetypes: RefreshArchetypesUseCase(updater: ArchetypeCatalogUpdater(
                indexer: ArchetypeIndexer(modelContainer: container, client: FakeLimitlessClient()),
                defaults: UserDefaults(suiteName: UUID().uuidString)!
            ))
        )
    }

    @Test func createsTheSearchedNameWithTheGivenArt() throws {
        let choice = try #require(viewModel.create(named: " Gholdengo ", iconCardID: "sv04-139"))

        let saved = try #require(try context.fetch(FetchDescriptor<CustomArchetype>()).first)
        #expect(choice.id == saved.archetypeID)
        #expect(choice.name == "Gholdengo")
        #expect(saved.iconCardID == "sv04-139")
    }

    @Test func aBlankNameCreatesNothing() throws {
        #expect(viewModel.create(named: "  ", iconCardID: nil) == nil)
        #expect(try context.fetchCount(FetchDescriptor<CustomArchetype>()) == 0)
    }
}
