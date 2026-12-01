import SwiftUI

/// Adds the deck to the sidebar, or takes it off.
struct DeckFavoriteButton: View {
    private enum Constants {
        static let favoriteSymbol = "star"
        static let unfavoriteSymbol = "star.slash"
    }

    let isFavorite: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        if isFavorite {
            Button(.decksUnfavoriteButton, systemImage: Constants.unfavoriteSymbol) { onChange(false) }
        } else {
            Button(.decksFavoriteButton, systemImage: Constants.favoriteSymbol) { onChange(true) }
        }
    }
}
