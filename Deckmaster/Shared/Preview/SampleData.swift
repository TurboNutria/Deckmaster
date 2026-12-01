#if DEBUG
import SwiftData
import SwiftUI

/// A small catalog and collection for previews and for launching with
/// `-DeckmasterSampleData YES`. Sets and counts are real; owned copies are not.
enum SampleData {
    static func makeDependencies() -> AppDependencies {
        // The sample catalog is made up: keep the launch check from refreshing it.
        UserDefaults.scratch.set(Date.now, forKey: CatalogUpdater.Constants.lastUpdatedKey)
        let dependencies = AppDependencies(modelContainer: try! StoreFactory.makeContainer(at: .inMemory), defaults: .scratch)
        seed(dependencies.modelContainer.mainContext)
        return dependencies
    }

    static func seed(_ context: ModelContext) {
        let series = CatalogSeries(seriesID: "me", name: "Mega Evolution")
        context.insert(series)

        let sets: [(id: String, code: String, name: String, official: Int, total: Int, owned: Int)] = [
            ("me06", "DLR", "Delta Reign", 103, 141, 58),
            ("me05", "PBL", "Pitch Black", 84, 120, 22),
            ("me03", "POR", "Perfect Order", 88, 124, 89),
        ]
        for (index, sample) in sets.enumerated() {
            let set = CatalogSet(setID: sample.id, name: sample.name)
            set.ptcglCode = sample.code
            set.officialCardCount = sample.official
            set.totalCardCount = sample.total
            set.isIndexed = true
            set.series = series
            context.insert(set)

            for number in 1...sample.owned {
                let cardID = "\(sample.id)-\(String(format: "%03d", number))"
                let owned = OwnedCard(cardID: cardID, variant: .normal, quantity: 1)
                owned.setID = sample.id
                owned.addedAt = .now.addingTimeInterval(Double(-index * 86_400 - number))
                context.insert(owned)
            }
        }

        context.insert(TrainerProfile(name: "Aura"))
        try? context.save()
        seedDeck(context)
        seedBinders(context)
    }

    /// One binder with a full cover and one with two cards, for the cover layouts.
    private static func seedBinders(_ context: ModelContext) {
        let binders = SwiftDataBinderRepository(context: context)
        let card = { (number: Int) in
            CollectibleCard(cardID: "me06-\(String(format: "%03d", number))", setID: "me06", name: "Card \(number)", functionalKey: nil)
        }
        if let favourites = try? binders.createBinder(name: "Favourites") {
            try? binders.add((1...9).map(card), toBinder: favourites)
        }
        if let pair = try? binders.createBinder(name: "Pair") {
            try? binders.add([card(10), card(11)], toBinder: pair)
        }
    }

    /// A deck on its second version, after a casual match on the first, so
    /// stats and testing have versions to compare. Matches against two
    /// archetypes give matchup advice something to read.
    private static func seedDeck(_ context: ModelContext) {
        let decks = SwiftDataDeckRepository(context: context)
        let play = SwiftDataPlayRepository(context: context)
        let list = [
            DeckEntry(cardID: "me06-001", name: "Zekrom", count: 4, category: .pokemon),
            DeckEntry(cardID: "me05-010", name: "Iono", count: 4, category: .trainer),
        ]
        guard let deckID = try? decks.createDeck(name: "Zekrom", format: .standard, cards: list) else { return }
        _ = try? play.logMatch(MatchDraft(date: .now.addingTimeInterval(-86_400), result: .win, deckID: deckID))
        _ = try? decks.saveList(list + [DeckEntry(cardID: "me03-020", name: "Arven", count: 2, category: .trainer)], deckID: deckID)

        let opponents: [(id: String, name: String, results: [MatchResult])] = [
            ("gardevoir-ex", "Gardevoir", [.loss, .win, .loss, .loss, .loss, .loss]),
            ("charizard-ex", "Charizard", [.win, .win, .loss, .win, .win]),
        ]
        for (offset, opponent) in opponents.enumerated() {
            for (index, result) in opponent.results.enumerated() {
                let wentFirst = index.isMultiple(of: 2)
                _ = try? play.logMatch(MatchDraft(
                    date: .now.addingTimeInterval(Double(-(offset * 10 + index + 2) * 3_600)),
                    result: result,
                    games: [GameRecord(result, wentFirst: wentFirst)],
                    opponentArchetypeID: opponent.id,
                    opponentArchetypeName: opponent.name,
                    deckID: deckID
                ))
            }
        }
    }
}

struct SampleDataPreview: PreviewModifier {
    static func makeSharedContext() -> AppDependencies {
        SampleData.makeDependencies()
    }

    func body(content: Content, context: AppDependencies) -> some View {
        content
            .modelContainer(context.modelContainer)
            .environment(\.dependencies, context)
            .environment(NavigationModel())
    }
}

extension PreviewTrait where T == Preview.ViewTraits {
    static var sampleData: Self { .modifier(SampleDataPreview()) }
}
#endif
