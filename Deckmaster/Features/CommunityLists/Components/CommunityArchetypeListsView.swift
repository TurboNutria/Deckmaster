import SwiftUI

/// One archetype's lists, best placed first. Opening one previews it.
struct CommunityArchetypeListsView: View {
    let group: CommunityArchetypeGroup
    let viewModel: CommunityListsViewModel
    let onCreated: (UUID) -> Void

    var body: some View {
        List {
            Section {
                ForEach(group.lists) { list in
                    NavigationLink {
                        CommunityListPreviewDestination(list: list, archetypeName: group.name, viewModel: viewModel, onCreated: onCreated)
                    } label: {
                        CommunityListRow(summary: CommunityListSummary(list))
                    }
                }
            }
            .listRowBackground(Color.themeSurface)
        }
        .themedGroupedList()
        .navigationTitle(Text(verbatim: group.name))
        .navigationBarTitleDisplayMode(.inline)
    }
}
