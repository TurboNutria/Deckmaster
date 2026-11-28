import SwiftData
import SwiftUI

/// The deck's grid, rules and versions come in the next step of M2.
struct DeckDetailView: View {
    private enum Constants {
        static let symbol = "rectangle.stack"
    }

    @Query private var decks: [Deck]

    init(deckID: UUID) {
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })
        descriptor.fetchLimit = 1
        _decks = Query(descriptor)
    }

    var body: some View {
        if let deck = decks.first {
            ContentUnavailableView {
                Label(deck.name, systemImage: Constants.symbol)
            } description: {
                Text(deck.summaryText)
            }
            .navigationTitle(deck.name)
        }
    }
}
