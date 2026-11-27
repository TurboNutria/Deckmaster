import SwiftUI

struct SetTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        static let codeSpacing: CGFloat = 4
        static let nameLineLimit = 2
        static let padding: CGFloat = 12
        static let cornerRadius: CGFloat = 12
    }

    let set: CatalogSet
    let progress: SetProgress?

    var body: some View {
        let owned = progress?.ownedCards ?? .zero
        let fraction = progress?.fraction ?? .zero
        VStack(alignment: .leading, spacing: Constants.spacing) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: set.ptcglCode ?? "")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer(minLength: Constants.codeSpacing)
                Text(fraction, format: .wholePercent)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Text(set.name)
                .font(.headline)
                .lineLimit(Constants.nameLineLimit, reservesSpace: true)
            ProgressBarView(fraction: fraction)
            Text(.collectionSetProgressLabel(owned, set.officialCardCount))
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(Constants.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: Constants.cornerRadius))
        .contentShape(.rect(cornerRadius: Constants.cornerRadius))
        .accessibilityElement(children: .combine)
    }
}
