import SwiftData
import SwiftUI

/// "All sets", then the binders in the trainer's order. Drag a binder to move it.
struct CollectionSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.collection.expanded"
        static let allSetsSymbol = "square.grid.2x2"
        static let newBinderSymbol = "plus"
    }

    @Query(sort: [SortDescriptor(\Binder.sortOrder), SortDescriptor(\Binder.createdAt)]) private var binders: [Binder]
    @SceneStorage(Constants.expandedKey) private var isExpanded = true
    @State private var isCreating = false
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Section {
            if isExpanded {
                NavigationLink(value: SidebarItem.allSets) {
                    Label(.sidebarAllSetsLink, systemImage: Constants.allSetsSymbol)
                }
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                ForEach(binders) { binder in
                    BinderSidebarRow(binder: binder)
                        .tag(SidebarItem.binder(id: binder.uuid))
                }
                .onMove(perform: move)
                Button(.sidebarNewBinderButton, systemImage: Constants.newBinderSymbol) { isCreating = true }
                    .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
            }
        } header: {
            SidebarSectionHeader(title: .sidebarCollectionHeader, isExpanded: $isExpanded)
        }
        .binderNameAlert(.bindersNewTitle, confirmLabel: .bindersCreateButton, isPresented: $isCreating) { name in
            // A failed save leaves the sidebar as it was; there's nothing to show it on.
            guard let binderID = try? CreateBinderUseCase(binders: dependencies.binders).execute(name: name) else { return }
            navigation?.show(.binder(id: binderID))
        }
    }

    private func move(from offsets: IndexSet, to destination: Int) {
        var binderIDs = binders.map(\.uuid)
        binderIDs.move(fromOffsets: offsets, toOffset: destination)
        try? ReorderBindersUseCase(binders: dependencies.binders).execute(binderIDs)
    }
}
