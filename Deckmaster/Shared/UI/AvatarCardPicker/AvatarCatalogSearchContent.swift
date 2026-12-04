import SwiftData
import SwiftUI

/// The whole catalog, searched by name or by "code number" as printed on the
/// card ("TWM 128"). The exact printing comes first.
struct AvatarCatalogSearchContent: View {
    private enum Constants {
        static let resultLimit = 200
        /// Never a stored number key, for searches without a number.
        static let noNumber = "\u{0}"
    }

    let query: CatalogSearchQuery
    let selectedCardID: String?
    let onChoose: (String) -> Void

    @Query private var nameMatches: [CatalogCard]
    @Query private var numberMatches: [CatalogCard]
    @Query private var sets: [CatalogSet]

    init(query: CatalogSearchQuery, selectedCardID: String?, onChoose: @escaping (String) -> Void) {
        self.query = query
        self.selectedCardID = selectedCardID
        self.onChoose = onChoose
        let term = query.normalizedText
        var descriptor = FetchDescriptor<CatalogCard>(
            predicate: #Predicate { $0.normalizedName.contains(term) },
            sortBy: [SortDescriptor(\.normalizedName), SortDescriptor(\.setID, order: .reverse)]
        )
        descriptor.fetchLimit = Constants.resultLimit
        _nameMatches = Query(descriptor)
        let numberKey = query.number?.key ?? Constants.noNumber
        _numberMatches = Query(filter: #Predicate<CatalogCard> { $0.numberKey == numberKey })
    }

    var body: some View {
        let cards = matches
        if cards.isEmpty {
            ContentUnavailableView.search(text: query.text)
        } else {
            AvatarCardGridView(cards: cards, selectedCardID: selectedCardID, onChoose: onChoose)
        }
    }

    private var matches: [CatalogCard] {
        let codes = Dictionary(sets.map { ($0.setID, $0.ptcglCode) }, uniquingKeysWith: { first, _ in first })
        let exact = numberMatches.filter { (codes[$0.setID] ?? nil) == query.setCode }
        var seen = Set<String>()
        return (exact + nameMatches).filter { seen.insert($0.cardID).inserted }
    }
}
