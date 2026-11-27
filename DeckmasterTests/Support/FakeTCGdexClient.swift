import Foundation
@testable import Deckmaster

/// Serves the recorded responses in Fixtures/TCGdex and logs every request.
nonisolated final class FakeTCGdexClient: TCGdexFetching {
    let requests = LockedBox<[String]>([])
    /// Requests named here fail with a 503, like the real outage.
    let failing = LockedBox<Set<String>>([])

    func seriesList() async throws -> [TCGdexSeriesBrief] { try respond("series") }
    func series(id: String) async throws -> TCGdexSeries { try respond("series-\(id)") }
    func set(id: String) async throws -> TCGdexSet { try respond("set-\(id)") }
    func card(id: String) async throws -> TCGdexCard { try respond("card-\(id)") }

    private func respond<Response: Decodable>(_ name: String) throws -> Response {
        requests.update { $0.append(name) }
        if failing.value.contains(name) {
            throw NetworkError.httpStatus(503)
        }
        return try Fixture.decode("tcgdex-\(name)")
    }
}
