import SwiftUI

/// The hero card beside the deck's name, format, archetype, size and,
/// when chosen, its record.
struct DeckImageHeader: View {
    private enum Constants {
        static let heroWidth: CGFloat = 110
        static let spacing: CGFloat = 16
        static let lineSpacing: CGFloat = 4
    }

    let content: DeckImageContent
    let heroImage: UIImage?
    let includesRecord: Bool
    let theme: CardTheme

    var body: some View {
        HStack(alignment: .center, spacing: Constants.spacing) {
            if let heroImage {
                Image(uiImage: heroImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Constants.heroWidth)
                    .clipShape(.rect(cornerRadius: CardImageView.Constants.largeCornerRadius / 2))
            }
            VStack(alignment: .leading, spacing: Constants.lineSpacing) {
                Text(content.name)
                    .font(.title.bold())
                Text(verbatim: details)
                    .font(.subheadline)
                    .foregroundStyle(theme.secondaryText)
                if includesRecord {
                    Text(content.record.recordText)
                        .font(.title3.bold())
                        .monospacedDigit()
                }
            }
        }
    }

    /// "Standard · Dragapult · 60 cards".
    private var details: String {
        [String(localized: content.format.title), content.archetypeName, String(localized: .deckCardCountLabel(content.cardCount))]
            .compactMap(\.self)
            .joined(separator: TextSeparator.middleDot)
    }
}
