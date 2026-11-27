import Foundation

/// The TCGdex API. TCGdex sometimes answers 503 for a moment, which the network client retries.
nonisolated struct TCGdexClient: TCGdexFetching {
    static let baseURL = URL(string: "https://api.tcgdex.net/v2/en")!

    var network = NetworkClient(baseURL: Self.baseURL)

    func seriesList() async throws -> [TCGdexSeriesBrief] {
        try await network.get(TCGdexEndpoint.seriesList)
    }

    func series(id: String) async throws -> TCGdexSeries {
        try await network.get(TCGdexEndpoint.series(id: id))
    }

    func set(id: String) async throws -> TCGdexSet {
        try await network.get(TCGdexEndpoint.set(id: id))
    }

    func card(id: String) async throws -> TCGdexCard {
        try await network.get(TCGdexEndpoint.card(id: id))
    }
}
