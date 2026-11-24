import SwiftUI

/// Recent tournaments become rows here in M3.
struct PlaySidebarSection: View {
    @SceneStorage("sidebar.play.expanded") private var isExpanded = true

    var body: some View {
        Section("Play", isExpanded: $isExpanded) {
            NavigationLink(value: SidebarItem.allMatches) {
                Label("All matches", systemImage: "trophy")
            }
        }
    }
}
