nonisolated enum NetworkError: Error, Equatable {
    case notFound
    case httpStatus(Int)

    /// Worth retrying: the server was busy or briefly down.
    var isTransient: Bool {
        switch self {
        case .notFound: false
        case .httpStatus(let status): status == HTTPStatus.tooManyRequests || status >= HTTPStatus.firstServerError
        }
    }
}
