import SwiftUI

/// The cover beside the binder's name and how many cards it holds.
/// Takes values, not the binder: a deleted model traps when read, and this
/// view can render on its own before the page notices.
struct BinderDetailHeaderView: View {
    private enum Constants {
        static let coverWidth: CGFloat = 96
        static let spacing: CGFloat = 16
        static let textSpacing: CGFloat = 4
    }

    let name: String
    let coverCardIDs: [String]
    let cardCount: Int

    @ScaledMetric(relativeTo: .body) private var coverWidth = Constants.coverWidth

    var body: some View {
        HStack(alignment: .bottom, spacing: Constants.spacing) {
            BinderCoverView(cardIDs: coverCardIDs)
                .frame(width: coverWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(name)
                    .font(.title.bold())
                Text(.bindersCardCountLabel(cardCount))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: .zero)
        }
        .accessibilityElement(children: .combine)
    }
}
