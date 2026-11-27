import SwiftUI

struct CardDetailHeaderView: View {
    private enum Constants {
        static let imageWidth: CGFloat = 260
        static let spacing: CGFloat = 10
        static let shadowOpacity = 0.2
        static let shadowRadius: CGFloat = 8
        static let shadowOffset: CGFloat = 4
    }

    let card: CatalogCard
    let set: CatalogSet?

    @ScaledMetric(relativeTo: .body) private var imageWidth = Constants.imageWidth

    var body: some View {
        VStack(spacing: Constants.spacing) {
            CardImageView(imageBaseURL: card.imageBaseURL, quality: .high)
                .frame(maxWidth: imageWidth)
                .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
                .accessibilityHidden(true)
            Text(card.name)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var subtitle: String {
        var parts: [String] = []
        if let set { parts.append(set.name) }
        parts.append(card.printedNumber(officialCount: set?.officialCardCount ?? .zero))
        if let rarity = card.rarity { parts.append(rarity) }
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
