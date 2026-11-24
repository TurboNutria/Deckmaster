import SwiftUI

struct SidebarDestinationView: View {
    let item: SidebarItem?

    var body: some View {
        switch item {
        case .allSets:
            PlaceholderView(title: "All sets", systemImage: "square.grid.2x2", message: "The collection arrives in step 6.")
        case .set(let id):
            PlaceholderView(title: "Set", systemImage: "rectangle.stack", message: "Set \(id) arrives in step 6.", next: .card(id: "\(id)-011"))
        case .allDecks:
            ComingSoonView(title: "Decks", systemImage: "rectangle.stack.fill")
        case .allMatches:
            ComingSoonView(title: "Play", systemImage: "trophy")
        case nil:
            ContentUnavailableView("Choose a section", systemImage: "sidebar.left")
        }
    }
}
