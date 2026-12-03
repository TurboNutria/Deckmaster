import SwiftUI

/// A card's art from TCGdex at card proportions, from the image cache when possible.
/// Given the card's name, a basic Energy TCGdex has no art for shows its type's token.
struct CardImageView: View {
    enum Constants {
        /// A Pokémon card is 63 × 88 mm.
        static let aspectRatio: CGFloat = 63 / 88
        static let largeCornerRadius: CGFloat = 14
        static let smallCornerRadius: CGFloat = 5
    }

    let imageBaseURL: URL?
    var quality: CardImageQuality = .low
    var cardName: String?

    @Environment(\.dependencies) private var dependencies
    @State private var image: PlatformImage?

    var body: some View {
        Group {
            if let image {
                Image(platformImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                CardPlaceholderView(energyType: energyType)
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

    /// TCGdex has no art for recent basic Energy, so it gets its type's token.
    private var energyType: CardHue? {
        guard imageBaseURL == nil, let cardName else { return nil }
        return CardHue.basicEnergyTypes(inCardsNamed: [cardName])?.first
    }
}
