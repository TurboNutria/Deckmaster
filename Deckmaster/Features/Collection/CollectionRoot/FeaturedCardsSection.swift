import SwiftData
import SwiftUI

struct FeaturedCardsSection: View {
    @Query private var cards: [CatalogCard]

    init(cardIDs: [String]) {
        _cards = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) }, sort: \.name)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Featured")
                .font(.title2.bold())
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 12) {
                    ForEach(cards) { card in
                        NavigationLink(value: Route.card(id: card.cardID)) {
                            FeaturedCardCell(card: card)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }
}
