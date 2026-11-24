import DeckmasterDomain
import SwiftUI

struct SetTileView: View {
    let set: CatalogSet
    let progress: SetProgress?

    var body: some View {
        let owned = progress?.ownedCards ?? 0
        let fraction = progress?.fraction ?? 0
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(set.ptcglCode ?? "")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 4)
                Text(fraction, format: .percent.precision(.fractionLength(0)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Text(set.name)
                .font(.headline)
                .lineLimit(2, reservesSpace: true)
            ProgressBarView(fraction: fraction)
            Text("\(owned) of \(set.officialCardCount)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
        .contentShape(.rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
