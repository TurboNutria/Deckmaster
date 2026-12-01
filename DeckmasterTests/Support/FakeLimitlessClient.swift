import Foundation
@testable import Deckmaster

/// Serves the recorded responses in Fixtures/Limitless and logs every request.
/// Every tournament answers with the same standings.
nonisolated final class FakeLimitlessClient: LimitlessFetching {
    let requests = LockedBox<[String]>([])
    /// Overrides the recorded tournament list of a format.
    let tournaments = LockedBox<[GameFormat: [LimitlessTournament]]>([:])
    let failsStandings = LockedBox(false)
    /// Overrides the recorded standings for every tournament.
    let standings = LockedBox<[LimitlessStanding]?>(nil)

    func tournaments(format: GameFormat, limit: Int) async throws -> [LimitlessTournament] {
        requests.update { $0.append("tournaments-\(format.rawValue)") }
        if let listed = tournaments.value[format] { return listed }
        return try Fixture.decode("limitless-tournaments-\(format.rawValue)")
    }

    func standings(tournamentID: String) async throws -> [LimitlessStanding] {
        requests.update { $0.append("standings-\(tournamentID)") }
        if failsStandings.value { throw NetworkError.httpStatus(503) }
        if let standings = standings.value { return standings }
        return try Fixture.decode("limitless-standings")
    }
}
