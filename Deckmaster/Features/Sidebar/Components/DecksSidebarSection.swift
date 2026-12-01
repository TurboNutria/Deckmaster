import SwiftData
import SwiftUI

/// "All decks", then the favorite decks that aren't archived, most recently played first.
struct DecksSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.decks.expanded"
        static let allDecksSymbol = "rectangle.stack"
    }

    @Query(
        filter: #Predicate<Deck> { $0.isFavorite && !$0.isArchived },
        sort: [SortDescriptor(\Deck.lastPlayedAt, order: .reverse), SortDescriptor(\Deck.updatedAt, order: .reverse)]
    )
    private var decks: [Deck]
    @SceneStorage(Constants.expandedKey) private var isExpanded = true

    var body: some View {
        Section {
            if isExpanded {
                NavigationLink(value: SidebarItem.allDecks) {
                    Label(.sidebarAllDecksLink, systemImage: Constants.allDecksSymbol)
                }
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                ForEach(decks) { deck in
                    DeckSidebarRow(deck: deck)
                        .tag(SidebarItem.deck(id: deck.uuid))
                }
            }
        } header: {
            SidebarSectionHeader(title: .sidebarDecksHeader, isExpanded: $isExpanded)
        }
    }
}
