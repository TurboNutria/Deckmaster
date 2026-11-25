import SwiftUI

/// A circle over the upper half of a card, where the artwork is.
///
/// Artwork windows differ between eras, so this is a fixed crop rather than an
/// exact one. Full-art cards look right with any crop.
struct CardArtworkCircleView: View {
    /// The circle's diameter as a share of the card's width.
    static let circleWidthFraction: CGFloat = 0.5
    /// How far above the card's centre the circle sits, as a share of the card's width.
    static let artworkCentreOffset: CGFloat = 0.3

    let imageBaseURL: URL?

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let cardWidth = side / Self.circleWidthFraction
            CardImageView(imageBaseURL: imageBaseURL, quality: .high)
                .frame(width: cardWidth, height: cardWidth / CardImageView.aspectRatio)
                .offset(y: cardWidth * Self.artworkCentreOffset)
                .frame(width: side, height: side)
                .clipShape(.circle)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
