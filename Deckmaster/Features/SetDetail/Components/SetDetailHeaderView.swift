import SwiftUI

struct SetDetailHeaderView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
    }

    let set: CatalogSet
    let progress: SetProgress?
    let secretRareCount: Int

    var body: some View {
        let owned = progress?.ownedCards ?? .zero
        let fraction = progress?.fraction ?? .zero
        VStack(alignment: .leading, spacing: Constants.spacing) {
            HStack(alignment: .firstTextBaseline) {
                Text(.setDetailProgressLabel(owned, set.officialCardCount))
                    .font(.title3.bold())
                    .monospacedDigit()
                Spacer()
                Text(summary(fraction: fraction))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ProgressBarView(fraction: fraction)
            if secretRareCount > 0 {
                Text(.setDetailSecretRaresLabel(secretRareCount))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func summary(fraction: Double) -> String {
        var parts = [fraction.formatted(.wholePercent)]
        if let code = set.ptcglCode { parts.append(code) }
        if let date = set.releaseDate { parts.append(date.formatted(.releaseMonth)) }
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
