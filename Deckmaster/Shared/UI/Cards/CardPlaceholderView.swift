import SwiftUI

/// Shown while art loads, or for cards TCGdex has no image for. A basic Energy
/// without art shows its type's token instead of the generic card glyph.
struct CardPlaceholderView: View {
    private enum Constants {
        static let symbol = "rectangle.portrait"
        /// Of the card's width.
        static let energyTokenScale: CGFloat = 0.5
    }

    var energyType: CardHue?

    var body: some View {
        Rectangle()
            .fill(.fill.tertiary)
            .overlay {
                if let energyType {
                    GeometryReader { proxy in
                        EnergyTokenView(type: energyType)
                            .frame(width: proxy.size.width * Constants.energyTokenScale)
                            .frame(width: proxy.size.width, height: proxy.size.height)
                    }
                } else {
                    Image(systemName: Constants.symbol)
                        .font(.title3)
                        .foregroundStyle(.tertiary)
                }
            }
            // Faded as one picture, so the fill doesn't show through a token.
            .compositingGroup()
    }
}
