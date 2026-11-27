/// The status codes the network layer tells apart.
nonisolated enum HTTPStatus {
    static let success = 200..<300
    static let notFound = 404
    static let tooManyRequests = 429
    static let firstServerError = 500
    /// What a response that is not HTTP (a file URL) counts as.
    static let assumedForNonHTTP = 200
}
