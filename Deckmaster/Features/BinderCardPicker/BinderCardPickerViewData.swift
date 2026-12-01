import Foundation

/// The collection by set, newest set first and in set order within it,
/// narrowed by a name search.
struct BinderCardPickerViewData {
    struct Item: Identifiable, Hashable {
        /// The card id.
        let id: String
        let name: String
        let imageBaseURL: URL?
        let card: CollectibleCard
    }

    struct Section: Identifiable {
        /// The set id.
        let id: String
        let name: String
        let items: [Item]
    }

    let sections: [Section]

    init(owned: [OwnedCard], catalog: [CatalogCard], sets: [CatalogSet], searchText: String) {
        let cardsByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        let search = NameNormalizer.normalize(searchText)

        var seen = Set<String>()
        var bySet: [String: [(item: Item, order: Int)]] = [:]
        for row in owned where row.quantity > 0 && seen.insert(row.cardID).inserted {
            let card = cardsByID[row.cardID]
            let normalized = card?.normalizedName ?? NameNormalizer.normalize(row.name)
            guard search.isEmpty || normalized.contains(search) else { continue }
            let item = Item(
                id: row.cardID,
                name: card?.name ?? row.name,
                imageBaseURL: card?.imageBaseURL,
                card: card?.collectible ?? CollectibleCard(cardID: row.cardID, setID: row.setID, name: row.name, functionalKey: nil)
            )
            bySet[row.setID, default: []].append((item, card?.sortIndex ?? CardNumber(row.localID).value ?? .max))
        }

        sections = bySet
            .map { setID, items in
                Section(
                    id: setID,
                    name: setsByID[setID]?.name ?? setID,
                    items: items.sorted { ($0.order, $0.item.id) < ($1.order, $1.item.id) }.map(\.item)
                )
            }
            .sorted {
                let left = setsByID[$0.id]?.releaseDate ?? .distantPast
                let right = setsByID[$1.id]?.releaseDate ?? .distantPast
                return (left, $1.id) > (right, $0.id)
            }
    }
}
