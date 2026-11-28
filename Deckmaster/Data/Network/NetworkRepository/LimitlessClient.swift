import Foundation

/// The public Limitless TCG Play API. Without a key it allows 50 requests
/// every 5 minutes; a 429 is retried like a busy server.
nonisolated struct LimitlessClient: LimitlessFetching {
    static let baseURL = URL(string: "https://play.limitlesstcg.com/api")!

    var network = NetworkClient(baseURL: Self.baseURL)

    func tournaments(format: GameFormat, limit: Int) async throws -> [LimitlessTournament] {
        try await network.get(LimitlessEndpoint.tournaments(format: format, limit: limit))
    }

    func standings(tournamentID: String) async throws -> [LimitlessStanding] {
        try await network.get(LimitlessEndpoint.standings(tournamentID: tournamentID))
    }
}
