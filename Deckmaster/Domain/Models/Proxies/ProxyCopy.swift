import Foundation

/// One card to print: a deck card with four missing copies gives four.
nonisolated struct ProxyCopy: Hashable, Sendable {
    let cardID: String
    let name: String
    let imageBaseURL: URL?
}
