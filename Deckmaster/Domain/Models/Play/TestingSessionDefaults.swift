import Foundation

/// What a new testing match needs to pick its version.
nonisolated struct TestingSessionDefaults: Hashable, Sendable {
    let deckID: UUID?
    /// The version of the session's most recently logged match, and when it was logged.
    let lastLogged: VersionStamp?
    /// The deck's newest version, and when it was made.
    let current: VersionStamp?
}
