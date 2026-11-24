import SwiftUI

struct FeaturedCardCell: View {
    let card: CatalogCard

    @ScaledMetric(relativeTo: .body) private var width: CGFloat = 110

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CardImageView(imageBaseURL: card.imageBaseURL)
            Text(card.name)
                .font(.footnote.weight(.semibold))
                .lineLimit(2)
            if let rarity = card.rarity {
                Text(rarity)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(width: width)
        .accessibilityElement(children: .combine)
    }
}
