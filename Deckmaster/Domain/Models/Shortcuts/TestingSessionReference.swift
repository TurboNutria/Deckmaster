import Foundation

/// A testing session a quick match joins.
nonisolated struct TestingSessionReference: Hashable, Sendable {
    let id: UUID
    let name: String
}
