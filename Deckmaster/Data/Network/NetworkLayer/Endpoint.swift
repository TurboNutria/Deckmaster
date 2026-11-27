/// A request a `NetworkRepository` can make, relative to its client's base URL.
nonisolated protocol Endpoint: Sendable {
    var path: String { get }
}
