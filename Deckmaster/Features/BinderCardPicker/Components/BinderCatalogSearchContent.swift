import SwiftData
import SwiftUI

/// The whole catalog, searched by name or by "code number" as printed on the
/// card ("TWM 128"). Cards not owned show grey, as in a set or a deck.
struct BinderCatalogSearchContent: View {
    private enum Constants {
        static let resultLimit = 200
        /// Never a stored number key, for searches without a number.
        static let noNumber = "\u{0}"
    }

    let query: CatalogSearchQuery
    let owned: [OwnedCard]
    let binderCardIDs: Set<String>
    @Binding var selection: [CollectibleCard]

    @Query private var nameMatches: [CatalogCard]
    @Query private var numberMatches: [CatalogCard]
    @Query private var sets: [CatalogSet]

    init(query: CatalogSearchQuery, owned: [OwnedCard], binderCardIDs: Set<String>, selection: Binding<[CollectibleCard]>) {
        self.query = query
        self.owned = owned
        self.binderCardIDs = binderCardIDs
        _selection = selection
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
        let codes = Dictionary(sets.map { ($0.setID, $0.ptcglCode) }, uniquingKeysWith: { first, _ in first })
        let exact = numberMatches.filter { (codes[$0.setID] ?? nil) == query.setCode }
        let data = BinderCardPickerViewData(matches: exact + nameMatches, owned: owned, sets: sets)
        if data.sections.isEmpty {
            ContentUnavailableView.search(text: query.text)
        } else {
            BinderCardPickerGrid(sections: data.sections, binderCardIDs: binderCardIDs, selection: $selection)
        }
    }
}
