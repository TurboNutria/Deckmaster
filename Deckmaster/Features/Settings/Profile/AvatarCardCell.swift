import SwiftUI

/// The card next to the circle it would make as avatar.
struct AvatarCardCell: View {
    let card: CatalogCard
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            CardArtworkCircleView(imageBaseURL: card.imageBaseURL)
                .frame(width: 72, height: 72)
                .overlay {
                    if isSelected {
                        Circle().strokeBorder(.tint, lineWidth: 3)
                    }
                }
            Text(card.name)
                .font(.caption)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
