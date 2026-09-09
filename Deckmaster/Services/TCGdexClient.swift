import Foundation

/// Read-only HTTP client for the TCGdex REST API.
///
/// A value type rather than an actor: it holds no mutable state, so callers can
/// use it from any isolation domain. `URLSession` handles its own concurrency.
///
/// Explicitly `nonisolated` because the target defaults to `MainActor`
/// isolation — networking has no business on the main actor.
nonisolated struct TCGdexClient: Sendable {
    enum Language: String, Sendable, CaseIterable {
        case en, es, fr, de, it, pt, nl, pl, ru, ja, ko
        case zhTw = "zh-tw"
        case zhCn = "zh-cn"

        /// The best-matching TCGdex language for the user's preferred locale,
        /// falling back to English.
        static var preferred: Language {
            let code = Locale.preferredLanguages.first
                .flatMap { Locale(identifier: $0).language.languageCode?.identifier }
            return code.flatMap(Language.init(rawValue:)) ?? .en
        }
    }

    enum Failure: Error, LocalizedError, Sendable {
        case invalidURL
        case notFound(String)
        case httpStatus(Int)
        case decoding(String)

        var errorDescription: String? {
            switch self {
            case .invalidURL:
                "Could not build a valid TCGdex URL."
            case .notFound(let path):
                "TCGdex has no resource at \(path)."
            case .httpStatus(let code):
                "TCGdex returned HTTP \(code)."
            case .decoding(let detail):
                "Could not decode the TCGdex response: \(detail)"
            }
        }
    }

    var language: Language
    private let session: URLSession
    private static let baseURL = URL(string: "https://api.tcgdex.net/v2")!

    init(language: Language = .preferred, session: URLSession = .shared) {
        self.language = language
        self.session = session
    }

    // MARK: - Endpoints

    /// Every series, i.e. the "eras" the collection screen groups expansions by.
    func series() async throws -> [TCGdexSeriesBrief] {
        try await get("series")
    }

    /// One series with the sets it contains.
    func series(id: String) async throws -> TCGdexSeriesDetail {
        try await get("series/\(id)")
    }

    /// Every set, ungrouped.
    func sets() async throws -> [TCGdexSetBrief] {
        try await get("sets")
    }

    /// One set with its full card list.
    func set(id: String) async throws -> TCGdexSetDetail {
        try await get("sets/\(id)")
    }

    /// Full detail for a single card, including variants.
    func card(id: String) async throws -> TCGdexCardDetail {
        try await get("cards/\(id)")
    }

    /// Cards whose name contains `name`, for the collection search field.
    func searchCards(name: String) async throws -> [TCGdexCardBrief] {
        try await get("cards", query: [URLQueryItem(name: "name", value: name)])
    }

    // MARK: - Transport

    private func get<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        let url = Self.baseURL
            .appending(path: language.rawValue)
            .appending(path: path)

        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw Failure.invalidURL
        }
        if !query.isEmpty { components.queryItems = query }
        guard let finalURL = components.url else { throw Failure.invalidURL }

        let (data, response) = try await session.data(from: finalURL)

        if let http = response as? HTTPURLResponse {
            switch http.statusCode {
            case 200..<300: break
            case 404: throw Failure.notFound(path)
            default: throw Failure.httpStatus(http.statusCode)
            }
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw Failure.decoding(String(describing: error))
        }
    }
}
