import SwiftData
import SwiftUI

struct AvatarCardGridView: View {
    private enum Constants {
        static let cellWidth: CGFloat = 96
        static let spacing: CGFloat = 12
    }

    let searchText: String
    let selectedCardID: String?
    let onChoose: (String) -> Void

    @Query private var cards: [CatalogCard]
    @Environment(\.dismiss) private var dismiss

    init(cardIDs: [String], searchText: String, selectedCardID: String?, onChoose: @escaping (String) -> Void) {
        self.searchText = searchText
        self.selectedCardID = selectedCardID
        self.onChoose = onChoose
        _cards = Query(filter: #Predicate { cardIDs.contains($0.cardID) }, sort: [SortDescriptor(\.normalizedName), SortDescriptor(\.setID, order: .reverse)])
    }

    var body: some View {
        let shown = searchText.isEmpty ? cards : cards.filter { $0.name.localizedStandardContains(searchText) }
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: Constants.cellWidth), spacing: Constants.spacing)], spacing: Constants.spacing) {
                ForEach(shown) { card in
                    Button {
                        onChoose(card.cardID)
                        dismiss()
                    } label: {
                        AvatarCardCell(card: card, isSelected: card.cardID == selectedCardID)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .overlay {
            if shown.isEmpty, !searchText.isEmpty {
                ContentUnavailableView.search(text: searchText)
            }
        }
    }
}
