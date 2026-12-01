import SwiftUI

/// The last tile on the binders shelf: an empty cover that creates a binder.
struct NewBinderTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        static let symbol = "plus"
        static let dash: [CGFloat] = [6, 4]
        static let lineWidth: CGFloat = 1.5
    }

    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            RoundedRectangle(cornerRadius: CardImageView.Constants.smallCornerRadius)
                .strokeBorder(.tertiary, style: StrokeStyle(lineWidth: Constants.lineWidth, dash: Constants.dash))
                .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
                .overlay {
                    Image(systemName: Constants.symbol)
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            Text(.sidebarNewBinderButton)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(width: width)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(.sidebarNewBinderButton))
        .accessibilityAddTraits(.isButton)
    }
}
