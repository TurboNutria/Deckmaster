import SwiftData
import SwiftUI

/// The owned cards by set. Reads the catalog only for the cards owned.
struct BinderCardPickerGrid: View {
    private enum Constants {
        static let cellWidth: CGFloat = 90
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
        static let sectionSpacing: CGFloat = 24
        static let headerSpacing: CGFloat = 8
        static let emptySymbol = "rectangle.stack"
        static let noResultsSymbol = "magnifyingglass"
    }

    let owned: [OwnedCard]
    let searchText: String
    let binderCardIDs: Set<String>
    /// In the order they were chosen.
    @Binding var selection: [CollectibleCard]

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth

    init(
        owned: [OwnedCard],
        searchText: String,
        binderCardIDs: Set<String>,
        selection: Binding<[CollectibleCard]>
    ) {
        self.owned = owned
        self.searchText = searchText
        self.binderCardIDs = binderCardIDs
        _selection = selection
        let cardIDs = owned.map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        let data = BinderCardPickerViewData(owned: owned, catalog: catalog, sets: sets, searchText: searchText)
        Group {
            if owned.isEmpty {
                ContentUnavailableView(.binderPickerEmptyLabel, systemImage: Constants.emptySymbol)
            } else if data.sections.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                        ForEach(data.sections) { section in
                            VStack(alignment: .leading, spacing: Constants.headerSpacing) {
                                Text(section.name)
                                    .font(.headline)
                                    .accessibilityAddTraits(.isHeader)
                                LazyVGrid(
                                    columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)],
                                    spacing: Constants.rowSpacing
                                ) {
                                    ForEach(section.items) { item in
                                        cell(item)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }

    private func cell(_ item: BinderCardPickerViewData.Item) -> some View {
        let isInBinder = binderCardIDs.contains(item.id)
        let isSelected = selection.contains { $0.cardID == item.id }
        return Button {
            if isSelected {
                selection.removeAll { $0.cardID == item.id }
            } else {
                selection.append(item.card)
            }
        } label: {
            BinderPickerCardCell(item: item, isSelected: isSelected, isInBinder: isInBinder)
        }
        .buttonStyle(.plain)
        .disabled(isInBinder)
    }
}
