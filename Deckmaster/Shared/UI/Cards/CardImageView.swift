import SwiftUI

/// A card's art from TCGdex at card proportions, from the image cache when possible.
struct CardImageView: View {
    static let aspectRatio: CGFloat = 63 / 88

    let imageBaseURL: URL?
    var quality: TCGdexAssets.Quality = .low

    @Environment(\.dependencies) private var dependencies
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                CardPlaceholderView()
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .clipShape(.rect(cornerRadius: quality == .high ? 14 : 5))
        .task(id: url) {
            guard let url else {
                image = nil
                return
            }
            image = dependencies.images.cachedImage(for: url)
            guard image == nil else { return }
            // Failures and cancellation leave the placeholder; the next appearance tries again.
            image = try? await dependencies.images.image(for: url)
        }
    }

    private var url: URL? {
        imageBaseURL.map { TCGdexAssets.cardImage($0, quality: quality) }
    }
}
