import SwiftData
import SwiftUI

/// Temporary development harness. Exists to prove the catalog pipeline works
/// end to end; replace it with the real Home screen from the sketch.
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \CachedSeries.releaseDate, order: .reverse)
    private var series: [CachedSeries]

    @State private var status = "Idle"
    @State private var isSyncing = false

    var body: some View {
        NavigationStack {
            List {
                Section("Status") {
                    Text(status)
                        .font(.footnote.monospaced())
                    Button(isSyncing ? "Syncing…" : "Sync series & sets") {
                        Task { await syncCatalog() }
                    }
                    .disabled(isSyncing)
                }

                ForEach(series) { entry in
                    Section(entry.name) {
                        ForEach(entry.sets ?? []) { set in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(set.name)
                                    Text(set.setID)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(set.officialCardCount)")
                                    .font(.callout.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Catalog harness")
        }
    }

    private func syncCatalog() async {
        isSyncing = true
        status = "Syncing…"
        let service = CatalogSyncService(modelContainer: modelContext.container)
        do {
            try await service.syncSeriesAndSets()
            let setCount = series.reduce(0) { $0 + ($1.sets?.count ?? 0) }
            status = "OK — \(series.count) series, \(setCount) sets"
        } catch {
            status = "FAILED — \(error.localizedDescription)"
        }
        isSyncing = false
    }
}

#Preview {
    ContentView()
        .modelContainer(try! DeckmasterStore.container(inMemory: true))
}
