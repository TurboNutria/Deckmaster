import DeckmasterDomain
import SwiftData
import SwiftUI

struct CollectionSidebarSection: View {
    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]
    @SceneStorage("sidebar.collection.expanded") private var isExpanded = true

    var body: some View {
        Section("Collection", isExpanded: $isExpanded) {
            NavigationLink(value: SidebarItem.allSets) {
                Label("All sets", systemImage: "square.grid.2x2")
            }
            ForEach(inProgress, id: \.setID) { progress in
                NavigationLink(value: SidebarItem.set(id: progress.setID)) {
                    SetProgressRow(name: setsByID[progress.setID]?.name ?? progress.setID, progress: progress)
                }
            }
        }
    }

    private var setsByID: [String: CatalogSet] {
        Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private var inProgress: [SetProgress] {
        let entries = owned.map { SetProgress.Entry(cardID: $0.cardID, setID: $0.setID, addedAt: $0.addedAt) }
        let totals = Dictionary(sets.map { ($0.setID, $0.totalCardCount) }, uniquingKeysWith: { first, _ in first })
        return SetProgress.inProgress(owned: entries, totals: totals, limit: 5)
    }
}
