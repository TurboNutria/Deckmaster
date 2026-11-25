import DeckmasterDomain
import SwiftUI

/// One era and its sets, newest first.
struct SeriesSetsSection: View {
    let name: String
    let sets: [CatalogSet]
    let progress: [String: SetProgress]

    @ScaledMetric(relativeTo: .body) private var tileWidth: CGFloat = 160

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(name)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: tileWidth), spacing: 12)], spacing: 12) {
                ForEach(sortedSets) { set in
                    NavigationLink(value: Route.set(id: set.setID)) {
                        SetTileView(set: set, progress: progress[set.setID])
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var sortedSets: [CatalogSet] {
        sets.sorted { ($0.releaseDate ?? .distantPast, $1.setID) > ($1.releaseDate ?? .distantPast, $0.setID) }
    }
}
