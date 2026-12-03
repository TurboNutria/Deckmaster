import SwiftUI

/// One card in the image with "×4"; its name on a plain tile when the art
/// isn't available, or its type's token for a basic Energy.
struct DeckImageCardTile: View {
    private enum Constants {
        static let cornerRadius: CGFloat = 3
        static let badgePadding: CGFloat = 3
        static let badgeHorizontalPadding: CGFloat = 4
        static let badgeVerticalPadding: CGFloat = 1
        static let namePadding: CGFloat = 4
        static let nameScale: CGFloat = 0.5
        /// Small enough that "Darkness" fits a tile without breaking.
        static let nameFontSize: CGFloat = 9
        static let nameLines = 4
        /// Keeps the name clear of the count badge.
        static let nameBottomPadding: CGFloat = 16
        static let badgeOpacity = 0.7
        /// Of the tile's width.
        static let energyTokenScale: CGFloat = 0.5
    }

    let card: DeckImageContent.Card
    let image: PlatformImage?

    var body: some View {
        Group {
            if let image {
                Image(platformImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                RoundedRectangle(cornerRadius: Constants.cornerRadius)
                    .fill(.fill.secondary)
                    .overlay {
                        if let energyType {
                            GeometryReader { proxy in
                                EnergyTokenView(type: energyType)
                                    .frame(width: proxy.size.width * Constants.energyTokenScale)
                                    .frame(width: proxy.size.width, height: proxy.size.height)
                            }
                        } else {
                            Text(card.name)
                                .font(.system(size: Constants.nameFontSize, weight: .semibold))
                                .multilineTextAlignment(.center)
                                .lineLimit(Constants.nameLines)
                                .minimumScaleFactor(Constants.nameScale)
                                .padding(Constants.namePadding)
                                .padding(.bottom, Constants.nameBottomPadding)
                        }
                    }
            }
        }
        .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
        .clipShape(.rect(cornerRadius: Constants.cornerRadius))
        .overlay(alignment: .bottomTrailing) {
            Text(.commonCopiesBadge(card.count))
                .font(.caption2.bold())
                .monospacedDigit()
                .padding(.horizontal, Constants.badgeHorizontalPadding)
                .padding(.vertical, Constants.badgeVerticalPadding)
                .background(.black.opacity(Constants.badgeOpacity), in: .capsule)
                .foregroundStyle(.white)
                .padding(Constants.badgePadding)
        }
    }

    /// TCGdex has no art for recent basic Energy, so it gets its type's token.
    private var energyType: CardHue? {
        CardHue.basicEnergyTypes(inCardsNamed: [card.name])?.first
    }
}
