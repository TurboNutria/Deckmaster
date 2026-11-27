import SwiftData
import SwiftUI

/// The card typed as "code number", e.g. "DLR 11".
struct ExactNumberMatchesSection: View {
    let setsByID: [String: CatalogSet]
    let filter: OwnershipFilter

    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]

    init(setIDs: [String], numberKey: String, setsByID: [String: CatalogSet], filter: OwnershipFilter) {
        self.setsByID = setsByID
        self.filter = filter
        _cards = Query(filter: #Predicate<CatalogCard> { setIDs.contains($0.setID) && $0.numberKey == numberKey })
        _owned = Query(filter: #Predicate<OwnedCard> { setIDs.contains($0.setID) })
    }

    var body: some View {
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        let matches = cards.filter { filter.includes(quantity: quantities[$0.cardID, default: 0]) }
        if !matches.isEmpty {
            Section(.searchCardNumberHeader) {
                ForEach(matches) { card in
                    NavigationLink(value: Route.card(id: card.cardID)) {
                        SearchCardRow(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                    }
                }
            }
        }
    }
}
