import SwiftUI

/// Makes the preview's view model only once the link is opened: a link
/// builds its destination for every row it shows.
struct CommunityListPreviewDestination: View {
    let list: CachedDeckList
    let archetypeName: String
    let viewModel: CommunityListsViewModel
    let onCreated: (UUID) -> Void

    var body: some View {
        CommunityListPreviewView(
            viewModel: viewModel.makePreview(of: list, archetypeName: archetypeName),
            onCreated: onCreated
        )
    }
}
