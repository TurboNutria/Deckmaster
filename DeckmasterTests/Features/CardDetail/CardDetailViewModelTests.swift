import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardDetailViewModelTests {
    private let context: ModelContext
    private let loader = FakeCardDetailsLoader()
    private let viewModel: CardDetailViewModel
    private let iono = CollectibleCard(cardID: "sv02-185", setID: "sv02", name: "Iono", functionalKey: .trainer(name: "Iono"))

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let collection = SwiftDataCollectionRepository(context: context)
        let binders = SwiftDataBinderRepository(context: context)
        viewModel = CardDetailViewModel(
            cardID: "sv02-185",
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: loader),
            setCardQuantity: SetCardQuantityUseCase(collection: collection),
            setCardFeatured: SetCardFeaturedUseCase(collection: collection),
            createBinder: CreateBinderUseCase(binders: binders),
            addCardsToBinder: AddCardsToBinderUseCase(binders: binders)
        )
    }

    @Test func loadsItsOwnDetails() async {
        await viewModel.loadDetails()

        #expect(loader.requests.value == [["sv02-185"]])
        #expect(viewModel.detailsState == .loaded)
    }

    @Test func aFailedLoadShowsAMessage() async {
        loader.error.value = URLError(.notConnectedToInternet)
        await viewModel.loadDetails()

        #expect(viewModel.detailsState == .failed(.errorOfflineMessage))
    }

    @Test func printingsAreCappedAndFailuresIgnored() async {
        loader.error.value = URLError(.timedOut)
        let ids = (1...60).map { "set-\($0)" }

        await viewModel.loadPrintings(ids)

        #expect(loader.requests.value.first?.count == CardDetailViewModel.Constants.maxPrintingsToLoad)
        #expect(viewModel.detailsState == .idle)
    }

    @Test func steppingWritesToTheCollection() throws {
        viewModel.setQuantity(2, variant: .reverse, of: iono)

        let rows = try context.fetch(FetchDescriptor<OwnedCard>())
        #expect(rows.map(\.quantity) == [2])
        #expect(rows.first?.variant == .reverse)
    }

    @Test func featuringMarksTheOwnedCard() throws {
        viewModel.setQuantity(1, variant: .normal, of: iono)
        viewModel.setFeatured(true)

        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).first?.isFeatured == true)
    }
}
