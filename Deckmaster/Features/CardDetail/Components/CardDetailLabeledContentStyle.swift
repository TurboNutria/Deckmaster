import SwiftUI

/// Label on the leading edge and value on the trailing one, as a List row
/// would lay them out, with the value in the card's text colour.
struct CardDetailLabeledContentStyle: LabeledContentStyle {
    private enum Constants {
        static let minimumGap: CGFloat = 16
    }

    let valueStyle: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Constants.minimumGap) {
            configuration.label
            Spacer(minLength: .zero)
            configuration.content
                .foregroundStyle(valueStyle)
                .multilineTextAlignment(.trailing)
        }
    }
}
