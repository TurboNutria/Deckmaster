import SwiftData
import SwiftUI

@main
struct DeckmasterApp: App {
    private let container: ModelContainer

    init() {
        do {
            container = try DeckmasterStore.container()
        } catch {
            // Nothing sensible to fall back to: without a store the app has no
            // collection, decks or tournaments. Fail loudly rather than limp on.
            fatalError("Could not create the Deckmaster model container: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .task {
                    SampleData.seedDecksAndTournaments(in: container.mainContext)
                }
        }
        .modelContainer(container)
    }
}
