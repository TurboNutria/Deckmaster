import Foundation
import Testing
@testable import Deckmaster

struct DeckDetailViewModelTests {
    private let details = FakeCardDetailsLoader()
    private let viewModel: DeckDetailViewModel

    init() {
        viewModel = DeckDetailViewModel(deckID: UUID(), loadCardDetails: LoadCardDetailsUseCase(cardDetails: details))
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
}
