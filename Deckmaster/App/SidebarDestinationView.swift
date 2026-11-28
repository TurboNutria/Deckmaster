import SwiftUI

struct SidebarDestinationView: View {
    private enum Constants {
        static let playSymbol = "trophy"
        static let chooseSectionSymbol = "sidebar.left"
    }

    let item: SidebarItem?

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Group {
            switch item {
            case .allSets:
                CollectionView()
            case .set(let id):
                SetDetailView(setID: id)
            case .allDecks:
                DecksView()
            case .deck(let id):
                DeckDetailView(viewModel: DeckDetailViewModel(deckID: id, dependencies: dependencies))
            case .allMatches:
                ComingSoonView(title: .playRootTitle, systemImage: Constants.playSymbol)
            case nil:
                ContentUnavailableView(.rootChooseSectionLabel, systemImage: Constants.chooseSectionSymbol)
            }
        }
        .containerBackground(.themeBackground, for: .navigation)
    }
}
