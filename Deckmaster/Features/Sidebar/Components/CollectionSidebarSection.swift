import SwiftData
import SwiftUI

struct CollectionSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.collection.expanded"
        static let allSetsSymbol = "square.grid.2x2"
        static let setsInProgressLimit = 5
    }

    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]
    @SceneStorage(Constants.expandedKey) private var isExpanded = true

    var body: some View {
        Section {
            if isExpanded {
                NavigationLink(value: SidebarItem.allSets) {
                    Label(.sidebarAllSetsLink, systemImage: Constants.allSetsSymbol)
                }
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                ForEach(inProgress, id: \.setID) { progress in
                    SetProgressRow(name: setsByID[progress.setID]?.name ?? progress.setID, progress: progress)
                        .tag(SidebarItem.set(id: progress.setID))
                }
            }
        } header: {
            SidebarSectionHeader(title: .sidebarCollectionHeader, isExpanded: $isExpanded)
        }
    }

    private var setsByID: [String: CatalogSet] {
        Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private var inProgress: [SetProgress] {
        let counts = Dictionary(sets.map { ($0.setID, $0.officialCardCount) }, uniquingKeysWith: { first, _ in first })
        return SetProgress.inProgress(owned: owned.map(\.progressEntry), officialCounts: counts, limit: Constants.setsInProgressLimit)
    }
}
