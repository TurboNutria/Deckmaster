import SwiftUI

struct RouteDestinationView: View {
    let route: Route

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Group {
            switch route {
            case .set(let id):
                SetDetailView(setID: id)
            case .card(let id):
                CardDetailView(viewModel: CardDetailViewModel(cardID: id, dependencies: dependencies))
            case .deck(let id):
                DeckDetailView(viewModel: DeckDetailViewModel(deckID: id, dependencies: dependencies))
            case .deckVersions(let deckID):
                DeckVersionsView(deckID: deckID)
            case .deckVersionChanges(let deckID, let number):
                DeckVersionChangesView(deckID: deckID, number: number)
            }
        }
        .containerBackground(.themeBackground, for: .navigation)
    }
}
