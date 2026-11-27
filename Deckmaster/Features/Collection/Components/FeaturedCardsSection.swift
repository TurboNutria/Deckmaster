import SwiftData
import SwiftUI

struct FeaturedCardsSection: View {
    private enum Constants {
        static let spacing: CGFloat = 10
        static let cardSpacing: CGFloat = 12
    }

    @Query private var cards: [CatalogCard]

    init(cardIDs: [String]) {
        _cards = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) }, sort: \.name)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(.collectionFeaturedHeader)
                .font(.title2.bold())
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Constants.cardSpacing) {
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
