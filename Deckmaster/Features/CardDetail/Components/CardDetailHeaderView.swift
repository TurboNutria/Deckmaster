import SwiftUI

struct CardDetailHeaderView: View {
    private enum Constants {
        static let imageWidth: CGFloat = 260
        static let spacing: CGFloat = 10
        static let shadowOpacity = 0.25
        static let shadowRadius: CGFloat = 16
        static let shadowOffset: CGFloat = 8
    }

    let card: CatalogCard
    let set: CatalogSet?
    let theme: CardTheme

    @ScaledMetric(relativeTo: .body) private var imageWidth = Constants.imageWidth
    @State private var isShowingImage = false
    @Namespace private var imageTransition

    var body: some View {
        VStack(spacing: Constants.spacing) {
            Group {
                if card.imageBaseURL != nil {
                    Button {
                        isShowingImage = true
                    } label: {
                        image
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(.cardDetailEnlargeImageButton))
                } else {
                    // Not a disabled button: that would dim a basic Energy's token.
                    image
                        .accessibilityHidden(true)
                }
            }
            .matchedTransitionSource(id: card.cardID, in: imageTransition)
            .frame(maxWidth: imageWidth)
            .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
            Text(card.name)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .fullScreenCover(isPresented: $isShowingImage) {
            CardImageViewer(cardName: card.name, imageBaseURL: card.imageBaseURL)
                .navigationTransition(.zoom(sourceID: card.cardID, in: imageTransition))
        }
    }

    private var image: some View {
        CardImageView(imageBaseURL: card.imageBaseURL, quality: .high, cardName: card.name)
    }

    private var subtitle: String {
        var parts: [String] = []
        if let set { parts.append(set.name) }
        parts.append(card.printedNumber(officialCount: set?.officialCardCount ?? .zero))
        if let rarity = card.rarity { parts.append(rarity) }
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
