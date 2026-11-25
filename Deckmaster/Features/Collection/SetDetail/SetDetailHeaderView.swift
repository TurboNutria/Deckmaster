import DeckmasterDomain
import SwiftUI

struct SetDetailHeaderView: View {
    let set: CatalogSet
    let progress: SetProgress?
    let secretRareCount: Int

    var body: some View {
        let owned = progress?.ownedCards ?? 0
        let fraction = progress?.fraction ?? 0
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(owned) of \(set.officialCardCount)")
                    .font(.title3.bold())
                    .monospacedDigit()
                Spacer()
                Text(summary(fraction: fraction))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ProgressBarView(fraction: fraction)
            if secretRareCount > 0 {
                Text("+\(secretRareCount) secret rares beyond the set number")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func summary(fraction: Double) -> String {
        var parts = [fraction.formatted(.percent.precision(.fractionLength(0)))]
        if let code = set.ptcglCode { parts.append(code) }
        if let date = set.releaseDate { parts.append(date.formatted(.dateTime.month(.abbreviated).year())) }
        return parts.joined(separator: " · ")
    }
}
