import SwiftUI

/// A deck's hero card as a circle, or a deck symbol while it has none.
struct DeckAvatarView: View {
    private enum Constants {
        static let symbol = "rectangle.stack.fill"
        static let symbolScale: CGFloat = 0.5
    }

    let cardID: String?

    var body: some View {
        if let cardID {
            CardAvatarView(cardID: cardID)
        } else {
            Circle()
                .fill(.fill.tertiary)
                .overlay {
                    GeometryReader { proxy in
                        Image(systemName: Constants.symbol)
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.secondary)
                            .frame(width: proxy.size.width * Constants.symbolScale)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
        }
    }
}
