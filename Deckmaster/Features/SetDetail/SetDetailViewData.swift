import Foundation

/// What the set grid shows, built from the set's cards and the owned rows.
struct SetDetailViewData {
    struct Item: Identifiable, Equatable {
        let id: String
        let name: String
        let printedNumber: String
        let imageBaseURL: URL?
        let quantity: Int
    }

    let items: [Item]
    /// Cards numbered above the official count.
    let secretRareCount: Int

    init(set: CatalogSet, cards: [CatalogCard], owned: [OwnedCard], filter: OwnershipFilter) {
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        items = cards
            .sorted { $0.sortIndex < $1.sortIndex }
            .map { card in
                Item(
                    id: card.cardID,
                    name: card.name,
                    printedNumber: card.printedNumber(officialCount: set.officialCardCount),
                    imageBaseURL: card.imageBaseURL,
                    quantity: quantities[card.cardID, default: 0]
                )
            }
            .filter { filter.includes(quantity: $0.quantity) }
        secretRareCount = max(.zero, set.totalCardCount - set.officialCardCount)
    }
}
