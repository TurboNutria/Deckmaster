import SwiftUI

struct DeckSidebarRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 32
        static let spacing: CGFloat = 12
        static let textSpacing: CGFloat = 2
    }

    let deck: Deck

    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide

    var body: some View {
        HStack(spacing: Constants.spacing) {
            DeckAvatarView(cardID: deck.heroCardID)
                .frame(width: avatarSide, height: avatarSide)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(deck.name)
                Text(deck.summaryText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            let record = deck.record
            if record.total > .zero {
                Text(record.recordText)
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
