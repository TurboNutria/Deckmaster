import SwiftUI

/// Recent tournaments become rows here in M3.
struct PlaySidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.play.expanded"
        static let allMatchesSymbol = "trophy"
    }

    @SceneStorage(Constants.expandedKey) private var isExpanded = true

    var body: some View {
        Section(.sidebarPlayHeader, isExpanded: $isExpanded) {
            NavigationLink(value: SidebarItem.allMatches) {
                Label(.sidebarAllMatchesLink, systemImage: Constants.allMatchesSymbol)
            }
        }
    }
}
