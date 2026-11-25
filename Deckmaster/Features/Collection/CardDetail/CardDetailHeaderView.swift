import SwiftUI

struct CardDetailHeaderView: View {
    let card: CatalogCard
    let set: CatalogSet?

    @ScaledMetric(relativeTo: .body) private var imageWidth: CGFloat = 260

    var body: some View {
        VStack(spacing: 10) {
            CardImageView(imageBaseURL: card.imageBaseURL, quality: .high)
                .frame(maxWidth: imageWidth)
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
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
        parts.append(card.printedNumber(officialCount: set?.officialCardCount ?? 0))
        if let rarity = card.rarity { parts.append(rarity) }
        return parts.joined(separator: " · ")
    }
}
