import SwiftUI

/// A circle over the upper half of a card, where the artwork is.
///
/// Artwork windows differ between eras, so this is a fixed crop rather than an
/// exact one. Full-art cards look right with any crop.
struct CardArtworkCircleView: View {
    private enum Constants {
        /// The circle's diameter as a share of the card's width.
        static let circleWidthFraction: CGFloat = 0.5
        /// How far above the card's centre the circle sits, as a share of the card's width.
        static let artworkCentreOffset: CGFloat = 0.3
        static let squareAspectRatio: CGFloat = 1
    }

    let imageBaseURL: URL?

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let cardWidth = side / Constants.circleWidthFraction
            CardImageView(imageBaseURL: imageBaseURL, quality: .high, placeholderAnchor: circleCentre)
                .frame(width: cardWidth, height: cardWidth / CardImageView.Constants.aspectRatio)
                .offset(y: cardWidth * Constants.artworkCentreOffset)
                .frame(width: side, height: side)
                .clipShape(.circle)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(Constants.squareAspectRatio, contentMode: .fit)
    }

    /// The circle's centre on the card, so a spinner or glyph shows inside the circle.
    private var circleCentre: UnitPoint {
        let half = UnitPoint.center.y
        return UnitPoint(x: UnitPoint.center.x, y: half - Constants.artworkCentreOffset * CardImageView.Constants.aspectRatio)
    }
}
