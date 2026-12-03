import SwiftUI

/// A card to choose: a check when chosen, faded when it's already in the binder.
struct BinderPickerCardCell: View {
    private enum Constants {
        static let namePadding: CGFloat = 8
        static let checkPadding: CGFloat = 4
        static let alreadyInOpacity = 0.4
        static let checkSymbol = "checkmark.circle.fill"
    }

    let item: BinderCardPickerViewData.Item
    let isSelected: Bool
    let isInBinder: Bool

    var body: some View {
        CardImageView(imageBaseURL: item.imageBaseURL, cardName: item.name)
            .overlay(alignment: .bottom) {
                if item.imageBaseURL == nil {
                    Text(item.name)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .padding(Constants.namePadding)
                }
            }
            .opacity(isInBinder ? Constants.alreadyInOpacity : 1)
            .overlay(alignment: .topTrailing) {
                if isSelected || isInBinder {
                    Image(systemName: Constants.checkSymbol)
                        .font(.title3)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, isInBinder ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(.themeHighlight))
                        .padding(Constants.checkPadding)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(item.name))
            .accessibilityValue(isInBinder ? Text(.binderPickerInBinderAccessibilityValue) : Text(verbatim: ""))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
