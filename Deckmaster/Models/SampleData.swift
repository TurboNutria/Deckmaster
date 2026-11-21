import Foundation
import OSLog
import SwiftData

/// Sample content for previews and for looking at the app on a simulator.
///
/// Decks, tournaments and ownership are user data — there is no API to seed
/// them from, so a fresh install has nothing to show and the adaptive sidebar
/// has no nested rows to display. This fills that gap.
///
/// Everything here is invented and DEBUG-only: the seeding functions compile
/// out of release builds, and each is a no-op unless the relevant store is
/// completely empty, so it can never overwrite real data.
enum SampleData {
    static func previewContainer() -> ModelContainer {
        // Previews are allowed to trap: a broken preview container is a
        // programming error, and there is nothing to degrade to.
        let container = try! DeckmasterStore.container(inMemory: true)
        seedDecksAndTournaments(in: ModelContext(container))
        return container
    }

    #if DEBUG

    /// Two decks and two tournaments, inserted only into an empty store.
    static func seedDecksAndTournaments(in context: ModelContext) {
        let log = Logger(subsystem: "dev.byaura.Deckmaster", category: "seed")

        let deckCount = (try? context.fetchCount(FetchDescriptor<Deck>())) ?? 0
        guard deckCount == 0 else { return }

        let todoCapa = Deck(name: "Todo Capa", wins: 1, losses: 10)
        let zekrom = Deck(name: "Zekrom", wins: 7, losses: 3)
        context.insert(todoCapa)
        context.insert(zekrom)

        let calendar = Calendar.current
        let tournaments = [
            Tournament(
                name: "Liga Local",
                date: calendar.date(byAdding: .day, value: -28, to: .now) ?? .now,
                city: "Madrid",
                latitude: 40.4168,
                longitude: -3.7038,
                wins: 4,
                losses: 2,
                placement: 2,
                deck: todoCapa
            ),
            Tournament(
                name: "Regional",
                date: calendar.date(byAdding: .day, value: -90, to: .now) ?? .now,
                city: "Barcelona",
                latitude: 41.3874,
                longitude: 2.1686,
                wins: 2,
                losses: 3,
                placement: 11,
                deck: zekrom
            ),
        ]
        tournaments.forEach(context.insert)

        // Logged rather than swallowed: a save failure here means the seed did
        // not happen, and a silent `try?` is how the store misconfiguration
        // that caused the launch crash stayed invisible for as long as it did.
        do {
            try context.save()
        } catch {
            log.error("Sample seed failed: \(error, privacy: .public)")
        }
    }

    /// Marks a deterministic slice of the newest sets' cards as owned, so the
    /// completion bars show something other than 0%.
    ///
    /// Runs only when nothing is owned yet, and only over sets whose cards have
    /// already been fetched — it never triggers network work of its own.
    static func seedOwnedCards(in context: ModelContext) {
        let ownedCount = (try? context.fetchCount(FetchDescriptor<CollectedCard>())) ?? 0
        guard ownedCount == 0 else { return }

        var descriptor = FetchDescriptor<CachedSet>(
            predicate: #Predicate { $0.hasFetchedCards == true },
            sortBy: [SortDescriptor(\.releaseDate, order: .reverse)]
        )
        descriptor.fetchLimit = 4

        guard let sets = try? context.fetch(descriptor), !sets.isEmpty else { return }

        for set in sets {
            let cards = (set.cards ?? []).sorted {
                $0.localID.localizedStandardCompare($1.localID) == .orderedAscending
            }
            // Every third card, so each set lands at a different-looking
            // completion rather than all of them at the same figure.
            for (index, card) in cards.enumerated() where index % 3 == 0 {
                context.insert(CollectedCard(cardID: card.cardID, variant: .normal, quantity: 1))
            }
        }

        try? context.save()
    }

    #else

    static func seedDecksAndTournaments(in context: ModelContext) {}
    static func seedOwnedCards(in context: ModelContext) {}

    #endif
}
