import SwiftUI

/// Each deck becomes a row here in M2.
struct DecksSidebarSection: View {
    @SceneStorage("sidebar.decks.expanded") private var isExpanded = true

    var body: some View {
        Section("Decks", isExpanded: $isExpanded) {
            NavigationLink(value: SidebarItem.allDecks) {
                Label("All decks", systemImage: "rectangle.stack")
            }
        }
    }
}
