import DeckmasterDomain
import SwiftData
import SwiftUI

struct SetDetailView: View {
    @Query private var sets: [CatalogSet]
    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @State private var filter = OwnershipFilter.all

    @ScaledMetric(relativeTo: .body) private var cellWidth: CGFloat = 100

    init(setID: String) {
        _sets = Query(filter: #Predicate<CatalogSet> { $0.setID == setID })
        _cards = Query(filter: #Predicate<CatalogCard> { $0.setID == setID }, sort: \.sortIndex)
        _owned = Query(filter: #Predicate<OwnedCard> { $0.setID == setID })
    }

    var body: some View {
        if let set = sets.first {
            let data = SetDetailViewData(set: set, cards: cards, owned: owned, filter: filter)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SetDetailHeaderView(set: set, progress: progress(for: set), secretRareCount: data.secretRareCount)
                    Picker("Show", selection: $filter) {
                        ForEach(OwnershipFilter.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: 10)], spacing: 14) {
                        ForEach(data.items) { item in
                            NavigationLink(value: Route.card(id: item.id)) {
                                SetCardCell(item: item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(set.name)
        } else {
            ContentUnavailableView("Set not found", systemImage: "rectangle.stack.badge.minus")
        }
    }

    private func progress(for set: CatalogSet) -> SetProgress? {
        SetProgress.compute(owned: owned.map(\.progressEntry), officialCounts: [set.setID: set.officialCardCount])[set.setID]
    }
}
