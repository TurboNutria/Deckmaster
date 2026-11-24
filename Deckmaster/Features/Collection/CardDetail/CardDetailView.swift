import SwiftData
import SwiftUI

struct CardDetailView: View {
    @State private var viewModel: CardDetailViewModel
    @Query private var cards: [CatalogCard]

    init(viewModel: CardDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        let cardID = viewModel.cardID
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
    }

    var body: some View {
        Group {
            if let card = cards.first {
                CardDetailContentView(card: card, viewModel: viewModel)
            } else {
                ContentUnavailableView("Card not found", systemImage: "rectangle.portrait.slash")
            }
        }
        .task { await viewModel.loadDetails() }
    }
}
