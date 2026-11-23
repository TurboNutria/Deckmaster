nonisolated enum TCGdexError: Error, Equatable {
    case notFound
    case httpStatus(Int)

    /// Worth retrying: the server was busy or briefly down.
    var isTransient: Bool {
        switch self {
        case .notFound: false
        case .httpStatus(let status): status == 429 || status >= 500
        }
    }
}
