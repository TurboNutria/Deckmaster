import SwiftUI

/// A card in a grid: in colour with a ×n badge when owned, faded grey when missing.
struct CardThumbnailView: View {
    /// How visible a missing card is. Shared with decks in M2.
    static let missingOpacity = 0.35

    let imageBaseURL: URL?
    let quantity: Int

    var body: some View {
        CardImageView(imageBaseURL: imageBaseURL)
            .saturation(quantity > 0 ? 1 : 0)
            .opacity(quantity > 0 ? 1 : Self.missingOpacity)
            .overlay(alignment: .topTrailing) {
                if quantity > 0 {
                    OwnedBadgeView(quantity: quantity)
                        .padding(4)
                }
            }
    }
}
