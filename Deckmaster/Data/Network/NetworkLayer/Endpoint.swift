import Foundation

/// A request a `NetworkRepository` can make, relative to its client's base URL.
nonisolated protocol Endpoint: Sendable {
    var path: String { get }
    var queryItems: [URLQueryItem] { get }
}

nonisolated extension Endpoint {
    var queryItems: [URLQueryItem] { [] }
}
