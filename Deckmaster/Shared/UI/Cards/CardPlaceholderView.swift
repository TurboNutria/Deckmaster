import SwiftUI

/// Stands in for a card's art: a spinner while it loads, the card glyph when
/// TCGdex has no image or it couldn't be loaded. A basic Energy without art
/// shows its type's token instead.
struct CardPlaceholderView: View {
    private enum Constants {
        static let symbol = "rectangle.portrait"
        /// Of the card's width.
        static let energyTokenScale: CGFloat = 0.5
        /// Narrower cards, such as the minis on a binder cover, get no spinner.
        static let minimumSpinnerWidth: CGFloat = 44
    }

    var energyType: CardHue?
    var isLoading = false
    /// Where the spinner, glyph or token sits, for views that show only part of the card.
    var contentAnchor: UnitPoint = .center

    var body: some View {
        Rectangle()
            .fill(.fill.tertiary)
            .overlay {
                GeometryReader { proxy in
                    Group {
                        if let energyType {
                            EnergyTokenView(type: energyType)
                                .frame(width: proxy.size.width * Constants.energyTokenScale)
                        } else if isLoading {
                            if proxy.size.width >= Constants.minimumSpinnerWidth {
                                DelayedProgressView()
                            }
                        } else {
                            Image(systemName: Constants.symbol)
                                .font(.title3)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .position(x: proxy.size.width * contentAnchor.x, y: proxy.size.height * contentAnchor.y)
                }
            }
            // Faded as one picture, so the fill doesn't show through a token.
            .compositingGroup()
    }
}
