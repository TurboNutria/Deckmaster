import SwiftData
import SwiftUI

/// The collection's cards, shown before searching. Reads the catalog only for those.
struct AvatarCollectionContent: View {
    let selectedCardID: String?
    let onChoose: (String) -> Void

    @Query private var cards: [CatalogCard]

    init(cardIDs: [String], selectedCardID: String?, onChoose: @escaping (String) -> Void) {
        self.selectedCardID = selectedCardID
        self.onChoose = onChoose
        _cards = Query(
            filter: #Predicate { cardIDs.contains($0.cardID) },
            sort: [SortDescriptor(\.normalizedName), SortDescriptor(\.setID, order: .reverse)]
        )
    }

    var body: some View {
        AvatarCardGridView(cards: cards, selectedCardID: selectedCardID, onChoose: onChoose)
    }
}
