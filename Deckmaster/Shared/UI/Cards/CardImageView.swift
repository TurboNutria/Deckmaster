import SwiftUI

/// A card's art from TCGdex at card proportions, from the image cache when possible.
struct CardImageView: View {
    enum Constants {
        /// A Pokémon card is 63 × 88 mm.
        static let aspectRatio: CGFloat = 63 / 88
        static let largeCornerRadius: CGFloat = 14
        static let smallCornerRadius: CGFloat = 5
    }

    let imageBaseURL: URL?
    var quality: CardImageQuality = .low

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
        .aspectRatio(Constants.aspectRatio, contentMode: .fit)
        .clipShape(.rect(cornerRadius: quality == .high ? Constants.largeCornerRadius : Constants.smallCornerRadius))
        .task(id: imageBaseURL) {
            guard let imageBaseURL else {
                image = nil
                return
            }
            let loadCardImage = LoadCardImageUseCase(images: dependencies.images)
            image = loadCardImage.cached(baseURL: imageBaseURL, quality: quality)
            guard image == nil else { return }
            // Failures and cancellation leave the placeholder; the next appearance tries again.
            image = try? await loadCardImage.execute(baseURL: imageBaseURL, quality: quality)
        }
    }
}
