import SwiftUI

struct SidebarDestinationView: View {
    let item: SidebarItem?

    var body: some View {
        switch item {
        case .allSets:
            CollectionRootView()
        case .set(let id):
            SetDetailView(setID: id)
        case .allDecks:
            ComingSoonView(title: "Decks", systemImage: "rectangle.stack.fill")
        case .allMatches:
            ComingSoonView(title: "Play", systemImage: "trophy")
        case nil:
            ContentUnavailableView("Choose a section", systemImage: "sidebar.left")
        }
    }
}
