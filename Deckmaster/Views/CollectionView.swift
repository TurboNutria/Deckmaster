import SwiftData
import SwiftUI

/// Expansions grouped by era, which is what the sketch's `MEGA` / `S8U`
/// headers are: TCGdex *series*.
struct CollectionView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \CachedSeries.releaseDate, order: .reverse) private var series: [CachedSeries]
    @Query private var collected: [CollectedCard]

    @State private var isSyncing = false
    @State private var syncError: String?

    var body: some View {
        List {
            if let syncError {
                Section {
                    Text(syncError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }

            if series.isEmpty, !isSyncing {
                ContentUnavailableView {
                    Label("No catalog yet", systemImage: "square.grid.2x2")
                } description: {
                    Text("Pull to load expansions from TCGdex.")
                }
            }

            ForEach(series) { era in
                Section(era.name) {
                    ForEach(sortedSets(of: era)) { set in
                        NavigationLink(value: set.setID) {
                            SetRow(set: set, owned: ownedCount(in: set))
                        }
                    }
                }
            }
        }
        .navigationTitle("Collection")
        .navigationDestination(for: String.self) { setID in
            SetDetailView(setID: setID)
        }
        .refreshable { await sync() }
        .overlay {
            if isSyncing, series.isEmpty {
                ProgressView("Loading catalog…")
            }
        }
        .task {
            // First launch only — afterwards the catalog is on disk and
            // refreshing is the user's call.
            if series.isEmpty { await sync() }
        }
    }

    private func sortedSets(of era: CachedSeries) -> [CachedSet] {
        (era.sets ?? []).sorted {
            ($0.releaseDate ?? .distantPast) > ($1.releaseDate ?? .distantPast)
        }
    }

    private func ownedCount(in set: CachedSet) -> Int {
        let prefix = "\(set.setID)-"
        let ids = collected.lazy
            .filter { $0.cardID.hasPrefix(prefix) && $0.quantity > 0 }
            .map(\.cardID)
        return Set(ids).count
    }

    private func sync() async {
        isSyncing = true
        syncError = nil
        let service = CatalogSyncService(modelContainer: modelContext.container)
        do {
            try await service.syncSeriesAndSets()
        } catch {
            syncError = error.localizedDescription
        }
        isSyncing = false
    }
}

struct SetRow: View {
    let set: CachedSet
    let owned: Int

    private var fraction: Double {
        guard set.officialCardCount > 0 else { return 0 }
        return min(Double(owned) / Double(set.officialCardCount), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(set.name)
                    .font(.body)
                Spacer(minLength: 8)
                Text("\(owned)/\(set.officialCardCount)")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: fraction)
                .progressViewStyle(.linear)
        }
        .padding(.vertical, 2)
    }
}

/// One expansion's cards. The card list is fetched the first time the set is
/// opened rather than at sync — pulling every set's cards up front would be
/// tens of thousands of rows nobody asked for.
struct SetDetailView: View {
    let setID: String

    @Environment(\.modelContext) private var modelContext
    @Query private var sets: [CachedSet]
    @State private var isLoading = false
    @State private var loadError: String?

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 10)]

    init(setID: String) {
        self.setID = setID
        _sets = Query(filter: #Predicate<CachedSet> { $0.setID == setID })
    }

    private var set: CachedSet? { sets.first }

    var body: some View {
        ScrollView {
            if let loadError {
                Text(loadError)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding()
            }

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(cards) { card in
                    CardThumbnail(card: card)
                }
            }
            .padding(16)
        }
        .overlay {
            if isLoading, cards.isEmpty {
                ProgressView("Loading cards…")
            }
        }
        .navigationTitle(set?.name ?? setID)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: setID) {
            guard let set, !set.hasFetchedCards else { return }
            await loadCards()
        }
    }

    private var cards: [CachedCard] {
        (set?.cards ?? []).sorted {
            $0.localID.localizedStandardCompare($1.localID) == .orderedAscending
        }
    }

    private func loadCards() async {
        isLoading = true
        loadError = nil
        let service = CatalogSyncService(modelContainer: modelContext.container)
        do {
            try await service.syncCards(forSet: setID)
            // DEBUG-only, and a no-op once anything is owned: gives the
            // completion bars real numbers to draw on a fresh simulator.
            SampleData.seedOwnedCards(in: modelContext)
        } catch {
            loadError = error.localizedDescription
        }
        isLoading = false
    }
}

struct CardThumbnail: View {
    let card: CachedCard

    var body: some View {
        AsyncImage(url: card.imageURL(quality: .low, format: .webp)) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFit()
            case .failure:
                placeholder.overlay {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundStyle(.tertiary)
                }
            default:
                placeholder
            }
        }
        .aspectRatio(5.0 / 7.0, contentMode: .fit)
        .clipShape(.rect(cornerRadius: 8))
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(.quaternary)
    }
}
