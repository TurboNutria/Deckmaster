import SwiftUI

/// Each deck becomes a row here in M2.
struct DecksSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.decks.expanded"
        static let allDecksSymbol = "rectangle.stack"
    }

    @SceneStorage(Constants.expandedKey) private var isExpanded = true

    var body: some View {
        Section {
            if isExpanded {
                NavigationLink(value: SidebarItem.allDecks) {
                    Label(.sidebarAllDecksLink, systemImage: Constants.allDecksSymbol)
                }
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
            }
        } header: {
            SidebarSectionHeader(title: .sidebarDecksHeader, isExpanded: $isExpanded)
        }
    }
}
