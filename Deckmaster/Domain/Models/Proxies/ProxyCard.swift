import Foundation

/// A deck card as the proxy sheet needs it.
nonisolated struct ProxyCard: Hashable, Sendable {
    let cardID: String
    let name: String
    let count: Int
    /// Copies the collection covers, reprints included.
    let owned: Int
    let imageBaseURL: URL?
}
