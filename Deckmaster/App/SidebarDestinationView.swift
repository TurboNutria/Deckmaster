import SwiftUI

struct SidebarDestinationView: View {
    private enum Constants {
        static let decksSymbol = "rectangle.stack.fill"
        static let playSymbol = "trophy"
        static let chooseSectionSymbol = "sidebar.left"
    }

    let item: SidebarItem?

    var body: some View {
        Group {
            switch item {
            case .allSets:
                CollectionView()
            case .set(let id):
                SetDetailView(setID: id)
            case .allDecks:
                ComingSoonView(title: .decksRootTitle, systemImage: Constants.decksSymbol)
            case .allMatches:
                ComingSoonView(title: .playRootTitle, systemImage: Constants.playSymbol)
            case nil:
                ContentUnavailableView(.rootChooseSectionLabel, systemImage: Constants.chooseSectionSymbol)
            }
        }
        .containerBackground(.themeBackground, for: .navigation)
    }
}
