#if os(macOS)
import SwiftUI

/// The deck being played, with its record; the menu switches it, favorites first.
struct QuickLogDeckMenu: View {
    private enum Constants {
        static let avatarSide: CGFloat = 36
        static let spacing: CGFloat = 10
        static let textSpacing: CGFloat = 2
    }

    let deck: Deck
    let decks: [Deck]
    let onSelect: (UUID) -> Void

    var body: some View {
        // Only the name goes in the menu: a Mac menu button keeps a label's
        // image at its own size, so the avatar would draw as the whole card.
        HStack(spacing: Constants.spacing) {
            DeckAvatarView(cardID: deck.heroCardID)
                .frame(width: Constants.avatarSide, height: Constants.avatarSide)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Menu {
                    Section {
                        ForEach(decks.filter(\.isFavorite)) { item in
                            Button(item.name) { onSelect(item.uuid) }
                        }
                    }
                    Section {
                        ForEach(decks.filter { !$0.isFavorite }) { item in
                            Button(item.name) { onSelect(item.uuid) }
                        }
                    }
                } label: {
                    Text(deck.name)
                        .font(.headline)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .accessibilityLabel(Text(.logMatchDeckLabel))
                .accessibilityValue(Text(deck.name))
                Text(deck.record.recordText)
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
    }
}
#endif
