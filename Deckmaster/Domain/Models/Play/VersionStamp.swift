import Foundation

/// A deck version's number and a date: when it was made, or when a match
/// was logged with it.
nonisolated struct VersionStamp: Hashable, Sendable {
    let number: Int
    let date: Date
}
