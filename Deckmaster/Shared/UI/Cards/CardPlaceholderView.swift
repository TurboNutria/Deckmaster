import SwiftUI

/// Shown while art loads, or for cards TCGdex has no image for.
struct CardPlaceholderView: View {
    private enum Constants {
        static let symbol = "rectangle.portrait"
    }

    var body: some View {
        Rectangle()
            .fill(.fill.tertiary)
            .overlay {
                Image(systemName: Constants.symbol)
                    .font(.title3)
                    .foregroundStyle(.tertiary)
            }
    }
}
