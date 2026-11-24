import SwiftUI

/// A card's art from TCGdex at card proportions, from the disk cache when possible.
struct CardImageView: View {
    static let aspectRatio: CGFloat = 63 / 88

    let imageBaseURL: URL?
    var quality: TCGdexAssets.Quality = .low

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Group {
            if let imageBaseURL {
                AsyncImage(request: dependencies.images.request(for: TCGdexAssets.cardImage(imageBaseURL, quality: quality))) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit()
                    } else {
                        CardPlaceholderView()
                    }
                }
            } else {
                CardPlaceholderView()
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .clipShape(.rect(cornerRadius: quality == .high ? 14 : 5))
    }
}
