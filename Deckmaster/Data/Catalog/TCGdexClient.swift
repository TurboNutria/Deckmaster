import Foundation

nonisolated struct TCGdexClient: TCGdexFetching {
    typealias Transport = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    var baseURL = URL(string: "https://api.tcgdex.net/v2/en")!
    var transport: Transport = { try await URLSession.shared.data(for: $0) }
    /// One delay per retry. TCGdex sometimes answers 503 for a moment.
    var retryDelays: [Duration] = [.milliseconds(500), .seconds(1), .seconds(2)]

    func seriesList() async throws -> [TCGdexSeriesBrief] {
        try await get("series")
    }

    func series(id: String) async throws -> TCGdexSeries {
        try await get("series/\(id)")
    }

    func set(id: String) async throws -> TCGdexSet {
        try await get("sets/\(id)")
    }

    func card(id: String) async throws -> TCGdexCard {
        try await get("cards/\(id)")
    }

    @concurrent
    private func get<Response: Decodable & Sendable>(_ path: String) async throws -> Response {
        let request = URLRequest(url: baseURL.appending(path: path))
        var attempt = 0
        while true {
            do {
                return try await fetchOnce(request)
            } catch where attempt < retryDelays.count && Self.isTransient(error) {
                try await Task.sleep(for: retryDelays[attempt])
                attempt += 1
            }
        }
    }

    private func fetchOnce<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let (data, response) = try await transport(request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 200
        switch status {
        case 200..<300: return try JSONDecoder().decode(Response.self, from: data)
        case 404: throw TCGdexError.notFound
        default: throw TCGdexError.httpStatus(status)
        }
    }

    private static func isTransient(_ error: any Error) -> Bool {
        if let error = error as? TCGdexError { return error.isTransient }
        guard let error = error as? URLError else { return false }
        return [.timedOut, .networkConnectionLost, .cannotConnectToHost].contains(error.code)
    }
}
