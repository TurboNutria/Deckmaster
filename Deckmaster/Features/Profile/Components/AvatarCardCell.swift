import SwiftUI

/// The card next to the circle it would make as avatar.
struct AvatarCardCell: View {
    private enum Constants {
        static let side: CGFloat = 72
        static let spacing: CGFloat = 6
        static let selectionLineWidth: CGFloat = 3
        static let nameLineLimit = 2
    }

    let card: CatalogCard
    let isSelected: Bool

    var body: some View {
        VStack(spacing: Constants.spacing) {
            CardArtworkCircleView(imageBaseURL: card.imageBaseURL)
                .frame(width: Constants.side, height: Constants.side)
                .overlay {
                    if isSelected {
                        Circle().strokeBorder(.themeHighlight, lineWidth: Constants.selectionLineWidth)
                    }
                }
            Text(card.name)
                .font(.caption)
                .lineLimit(Constants.nameLineLimit)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
