import SwiftData
import SwiftUI

/// Reprints that count towards the same card: in colour when owned.
struct OtherPrintingsRow: View {
    let cards: [CatalogCard]
    let setsByID: [String: CatalogSet]

    @Query private var owned: [OwnedCard]
    @ScaledMetric(relativeTo: .body) private var width: CGFloat = 84

    init(cards: [CatalogCard], setsByID: [String: CatalogSet]) {
        self.cards = cards
        self.setsByID = setsByID
        let ids = cards.map(\.cardID)
        _owned = Query(filter: #Predicate<OwnedCard> { ids.contains($0.cardID) })
    }

    var body: some View {
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(cards) { card in
                    NavigationLink(value: Route.card(id: card.cardID)) {
                        VStack(spacing: 4) {
                            CardThumbnailView(imageBaseURL: card.imageBaseURL, quantity: quantities[card.cardID, default: 0])
                            Text(label(for: card))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .frame(width: width)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
    }

    private func label(for card: CatalogCard) -> String {
        let code = setsByID[card.setID]?.ptcglCode ?? card.setID
        return "\(code) \(card.localID)"
    }
}
