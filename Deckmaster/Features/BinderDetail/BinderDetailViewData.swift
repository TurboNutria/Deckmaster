import Foundation

/// A binder's cards in its order, with what the collection holds of each.
struct BinderDetailViewData {
    struct Item: Identifiable, Hashable {
        /// The card id.
        let id: String
        let name: String
        let imageBaseURL: URL?
        let quantity: Int
        let isOnCover: Bool
    }

    let items: [Item]

    init(binder: Binder, catalog: [CatalogCard], owned: [OwnedCard]) {
        let cardsByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        let names = Dictionary((binder.cards ?? []).map { ($0.cardID, $0.name) }, uniquingKeysWith: { first, _ in first })
        let cover = Set(binder.coverCardIDs)
        items = binder.uniqueCardIDs.map { cardID in
            let card = cardsByID[cardID]
            return Item(
                id: cardID,
                name: card?.name ?? names[cardID] ?? cardID,
                imageBaseURL: card?.imageBaseURL,
                quantity: quantities[cardID, default: 0],
                isOnCover: cover.contains(cardID)
            )
        }
    }
}
