import CoreLocation
import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct TournamentViewModelTests {
    private let context: ModelContext
    private let dependencies: AppDependencies
    private let venues = FakeVenueSearch()
    private let location = FakeLocation()
    private let now = Date(timeIntervalSince1970: 2_000_000_000)

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        dependencies = AppDependencies(
            modelContainer: container,
            limitless: FakeLimitlessClient(),
            location: location,
            venues: venues,
            defaults: UserDefaults(suiteName: UUID().uuidString)!
        )
        context = container.mainContext
    }

    // MARK: Editor

    @Test func aNewTournamentStartsTodayInProgressOnTheLastDeckPlayed() throws {
        let deckID = try dependencies.decks.createDeck(name: "Zekrom", format: .standard, cards: [])
        try dependencies.play.logMatch(MatchDraft(date: now, result: .win, deckID: deckID))
        let now = now

        let editor = TournamentEditorViewModel.new(dependencies: dependencies, now: { now })

        #expect(editor.isNew)
        #expect(editor.draft.date == now)
        #expect(!editor.draft.isFinished)
        #expect(editor.draft.deckID == deckID)
    }

    @Test func aPastDateStartsFinishedAndTodayDoesNot() {
        let now = now
        let editor = TournamentEditorViewModel.new(dependencies: dependencies, now: { now })

        editor.date = now.addingTimeInterval(-.days(3))
        #expect(editor.draft.isFinished)

        editor.date = now
        #expect(!editor.draft.isFinished)
    }

    @Test func editingKeepsFinishedAsItWas() throws {
        let id = try dependencies.play.createTournament(TournamentDraft(name: "Cup", date: now, category: .leagueCup))
        let tournament = try fetchTournament(id)
        let editor = TournamentEditorViewModel.edit(tournament, dependencies: dependencies)

        editor.date = now.addingTimeInterval(-.days(30))

        #expect(!editor.draft.isFinished)
    }

    @Test func aBlankNameTakesTheCategorys() throws {
        let editor = TournamentEditorViewModel.new(dependencies: dependencies)
        editor.draft.category = .regional

        #expect(editor.save())

        #expect(try context.fetch(FetchDescriptor<Tournament>()).first?.name == String(localized: TournamentCategory.regional.title))
    }

    @Test func aPlacingWorseThanLastIsNotSaved() throws {
        let editor = TournamentEditorViewModel.new(dependencies: dependencies)
        editor.draft.isFinished = true
        editor.draft.placing = 40
        editor.draft.playerCount = 32

        #expect(!editor.isPlacingPossible)
        #expect(!editor.save())
        #expect(try context.fetchCount(FetchDescriptor<Tournament>()) == 0)
    }

    // MARK: Detail

    @Test func finishingSavesTheResult() throws {
        let id = try dependencies.play.createTournament(TournamentDraft(name: "Cup", date: now, category: .leagueCup))
        let detail = TournamentDetailViewModel(tournamentID: id, dependencies: dependencies)

        #expect(!detail.finish(placing: 5, playerCount: 3))
        #expect(try !fetchTournament(id).isFinished)

        #expect(detail.finish(placing: 2, playerCount: 32))
        #expect(try fetchTournament(id).isFinished)
        #expect(try fetchTournament(id).placingText != nil)
    }

    @Test func deletingRemovesItAndItsRounds() throws {
        let id = try dependencies.play.createTournament(TournamentDraft(name: "Cup", date: now, category: .leagueCup))
        try dependencies.play.logMatch(MatchDraft(date: now, result: .win, tournamentID: id, round: 1))

        #expect(TournamentDetailViewModel(tournamentID: id, dependencies: dependencies).delete())

        #expect(try context.fetchCount(FetchDescriptor<Tournament>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 0)
    }

    // MARK: Venue search

    @Test func venueSearchAsksForLocationOnceAndSearchesNearby() async {
        location.coordinate.value = CLLocationCoordinate2D(latitude: 40.4, longitude: -3.7)
        let search = VenueSearchViewModel(dependencies: dependencies)

        await search.search("card")
        await search.search("card hub")

        #expect(location.asks.value == 1)
        #expect(venues.queries.value.map(\.0) == ["card", "card hub"])
        #expect(venues.queries.value.map(\.1) == [true, true], "Both searched near the person")
        #expect(search.results.map(\.name) == ["Card Hub"])
    }

    @Test func aBlankQueryFindsNothingWithoutSearching() async {
        let search = VenueSearchViewModel(dependencies: dependencies)
        await search.search("  ")
        #expect(search.results.isEmpty)
        #expect(venues.queries.value.isEmpty)
        #expect(location.asks.value == 0, "Location isn't asked before anything is typed")
    }

    private func fetchTournament(_ uuid: UUID) throws -> Tournament {
        try #require(try context.fetch(FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == uuid })).first)
    }
}
