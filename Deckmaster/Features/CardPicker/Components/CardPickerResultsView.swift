import SwiftData
import SwiftUI

/// "Code number" matches first, then cards whose name contains the text,
/// each name's newest printing first.
struct CardPickerResultsView: View {
    private enum Constants {
        static let resultLimit = 100
        /// Never a stored number key, for searches without a number.
        static let noNumber = "\u{0}"
    }

    let query: CatalogSearchQuery
    let onPick: (PickedCard) -> Void

    @Query private var nameMatches: [CatalogCard]
    @Query private var numberMatches: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Query private var owned: [OwnedCard]

    init(query: CatalogSearchQuery, onPick: @escaping (PickedCard) -> Void) {
        self.query = query
        self.onPick = onPick
        let term = query.normalizedText
        var descriptor = FetchDescriptor<CatalogCard>(
            predicate: #Predicate { $0.normalizedName.contains(term) },
            sortBy: [SortDescriptor(\.normalizedName)]
        )
        descriptor.fetchLimit = Constants.resultLimit
        _nameMatches = Query(descriptor)
        let numberKey = query.number?.key ?? Constants.noNumber
        _numberMatches = Query(filter: #Predicate<CatalogCard> { $0.numberKey == numberKey })
    }

    var body: some View {
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        let exact = numberMatches.filter { setsByID[$0.setID]?.ptcglCode == query.setCode }
        let byName = nameMatches.sorted { lhs, rhs in
            if lhs.normalizedName != rhs.normalizedName { return lhs.normalizedName < rhs.normalizedName }
            return (setsByID[lhs.setID]?.releaseDate ?? .distantPast) > (setsByID[rhs.setID]?.releaseDate ?? .distantPast)
        }
        List {
            Group {
                ForEach(exact + byName) { card in
                    Button {
                        // Name matches hold the card's other printings, unless the
                        // search hit the result limit first.
                        onPick(card.picked(set: setsByID[card.setID], reprints: LegalReprints(catalog: nameMatches, sets: sets)))
                    } label: {
                        SearchCardRow(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                    }
                    .tint(.primary)
                }
            }
            .listRowBackground(Color.themeSurface)
        }
        .themedGroupedList()
        .overlay {
            if exact.isEmpty, byName.isEmpty {
                ContentUnavailableView.search(text: query.text)
            }
        }
    }
}
