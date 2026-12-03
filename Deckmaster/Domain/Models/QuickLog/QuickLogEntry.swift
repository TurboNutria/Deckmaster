import Foundation

/// One game logged from the menu bar: PTCGL plays best of one.
nonisolated struct QuickLogEntry: Hashable, Sendable {
    let deckID: UUID
    let destination: QuickLogDestination
    let result: MatchResult
    /// Nil when it wasn't noted.
    let wentFirst: Bool?
    let opponent: ArchetypeChoice?
}
