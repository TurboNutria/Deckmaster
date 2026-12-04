import Foundation

/// Cards to choose by set, newest set first and in set order within it:
/// the collection, or a catalog search that also finds cards not owned.
struct BinderCardPickerViewData {
    struct Item: Identifiable, Hashable {
        /// The card id.
        let id: String
        let name: String
        let imageBaseURL: URL?
        let isOwned: Bool
        let card: CollectibleCard
    }

    struct Section: Identifiable {
        /// The set id.
        let id: String
        let name: String
        let items: [Item]
    }

    private struct Entry {
        let setID: String
        let order: Int
        let item: Item
    }

    private enum Constants {
        /// Never a set id.
        static let chosenSectionID = "\u{0}chosen"
    }

    let sections: [Section]

    /// Every owned printing, once, after the chosen cards not owned: a search
    /// found those, and they'd vanish once it's cleared.
    init(owned: [OwnedCard], catalog: [CatalogCard], sets: [CatalogSet], chosen: [CollectibleCard]) {
        let cardsByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        var seen = Set<String>()
        let entries = owned.filter { $0.quantity > 0 && seen.insert($0.cardID).inserted }.map { row in
            let card = cardsByID[row.cardID]
            return Entry(
                setID: row.setID,
                order: card?.sortIndex ?? CardNumber(row.localID).value ?? .max,
                item: Item(
                    id: row.cardID,
                    name: card?.name ?? row.name,
                    imageBaseURL: card?.imageBaseURL,
                    isOwned: true,
                    card: card?.collectible ?? CollectibleCard(cardID: row.cardID, setID: row.setID, name: row.name, functionalKey: nil)
                )
            )
        }
        let notOwned = chosen.filter { seen.insert($0.cardID).inserted }.map { card in
            Item(
                id: card.cardID,
                name: cardsByID[card.cardID]?.name ?? card.name,
                imageBaseURL: cardsByID[card.cardID]?.imageBaseURL,
                isOwned: false,
                card: card
            )
        }
        let chosenSection = Section(
            id: Constants.chosenSectionID,
            name: String(localized: .binderPickerChosenNotOwnedHeader),
            items: notOwned
        )
        self.init(entries, sets: sets, leading: notOwned.isEmpty ? nil : chosenSection)
    }

    /// Catalog cards, owned or not.
    init(matches: [CatalogCard], owned: [OwnedCard], sets: [CatalogSet]) {
        let ownedIDs = Set(owned.filter { $0.quantity > 0 }.map(\.cardID))
        var seen = Set<String>()
        let entries = matches.filter { seen.insert($0.cardID).inserted }.map { card in
            Entry(
                setID: card.setID,
                order: card.sortIndex,
                item: Item(
                    id: card.cardID,
                    name: card.name,
                    imageBaseURL: card.imageBaseURL,
                    isOwned: ownedIDs.contains(card.cardID),
                    card: card.collectible
                )
            )
        }
        self.init(entries, sets: sets)
    }

    private init(_ entries: [Entry], sets: [CatalogSet], leading: Section? = nil) {
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        let bySetSections = Dictionary(grouping: entries, by: \.setID)
            .map { setID, entries in
                Section(
                    id: setID,
                    name: setsByID[setID]?.name ?? setID,
                    items: entries.sorted { ($0.order, $0.item.id) < ($1.order, $1.item.id) }.map(\.item)
                )
            }
            .sorted {
                let left = setsByID[$0.id]?.releaseDate ?? .distantPast
                let right = setsByID[$1.id]?.releaseDate ?? .distantPast
                return (left, $1.id) > (right, $0.id)
            }
        sections = (leading.map { [$0] } ?? []) + bySetSections
    }
}
