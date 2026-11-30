import SwiftUI

/// Label on the leading edge and value on the trailing one, as a List row
/// would lay them out, for rows on a `GlassSection`.
struct RowLabeledContentStyle: LabeledContentStyle {
    private enum Constants {
        static let minimumGap: CGFloat = 16
    }

    var valueStyle: Color = .secondary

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
