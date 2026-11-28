import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct PlayUseCasesTests {
    private let context: ModelContext
    private let play: SwiftDataPlayRepository
    private let day = Date(timeIntervalSince1970: 1_000_000)

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        play = SwiftDataPlayRepository(context: context)
    }

    @Test func gamesSetTheResultOverWhatWasPicked() throws {
        let id = try LogMatchUseCase(play: play).execute(MatchDraft(
            date: day, result: .win, games: [GameRecord(.loss), GameRecord(.win), GameRecord(.loss)]
        ))
        #expect(try fetchMatch(id).result == .loss)
    }

    @Test func withoutGamesThePickedResultStays() throws {
        let id = try LogMatchUseCase(play: play).execute(MatchDraft(date: day, result: .tie, notes: "  ID in top cut \n"))
        #expect(try fetchMatch(id).result == .tie)
        #expect(try fetchMatch(id).notes == "ID in top cut")
    }

    @Test func aRoundWithoutANumberTakesTheNext() throws {
        let tournamentID = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup))
        let log = LogMatchUseCase(play: play)

        let first = try log.execute(MatchDraft(date: day, result: .win, tournamentID: tournamentID))
        let third = try log.execute(MatchDraft(date: day, result: .win, tournamentID: tournamentID, round: 3))
        let fourth = try log.execute(MatchDraft(date: day, result: .loss, tournamentID: tournamentID))

        #expect(try [first, third, fourth].map { try fetchMatch($0).round } == [1, 3, 4])
    }

    @Test func editingKeepsTheMatch() throws {
        let log = LogMatchUseCase(play: play)
        let id = try log.execute(MatchDraft(date: day, result: .win))

        #expect(try log.execute(MatchDraft(date: day, result: .loss), matchID: id) == id)
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 1)
        #expect(try fetchMatch(id).result == .loss)
    }

    @Test func aBlankTournamentNameFallsBack() throws {
        let id = try SaveTournamentUseCase(play: play).execute(
            TournamentDraft(name: "   ", date: day, category: .leagueCup),
            fallbackName: "League Cup"
        )
        #expect(try fetchTournament(id).name == "League Cup")
    }

    @Test func onlyAFinishedTournamentKeepsAPlacing() throws {
        let save = SaveTournamentUseCase(play: play)
        let inProgress = try save.execute(TournamentDraft(name: "Cup", date: day, category: .leagueCup, placing: 3, playerCount: 20), fallbackName: "")
        let finished = try save.execute(TournamentDraft(name: "Cup", date: day, category: .leagueCup, isFinished: true, placing: 3, playerCount: 0), fallbackName: "")

        #expect(try fetchTournament(inProgress).placing == nil)
        #expect(try fetchTournament(finished).placing == 3)
        #expect(try fetchTournament(finished).playerCount == nil, "Zero players means none was given")
    }

    @Test func finishingIgnoresEmptyNumbers() throws {
        let id = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup))
        try FinishTournamentUseCase(play: play).execute(tournamentID: id, placing: 0, playerCount: 18)
        #expect(try fetchTournament(id).isFinished)
        #expect(try fetchTournament(id).placing == nil)
        #expect(try fetchTournament(id).playerCount == 18)
    }

    @Test func deletingWorksThroughTheUseCases() throws {
        let tournamentID = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup))
        let matchID = try play.logMatch(MatchDraft(date: day, result: .win))

        try DeleteMatchUseCase(play: play).execute(matchID: matchID)
        try DeleteTournamentUseCase(play: play).execute(tournamentID: tournamentID)

        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<Tournament>()) == 0)
    }

    private func fetchMatch(_ uuid: UUID) throws -> Match {
        try #require(try context.fetch(FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == uuid })).first)
    }

    private func fetchTournament(_ uuid: UUID) throws -> Tournament {
        try #require(try context.fetch(FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == uuid })).first)
    }
}
