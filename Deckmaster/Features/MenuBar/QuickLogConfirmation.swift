import Foundation

/// The match just logged, while it can still be undone.
struct QuickLogConfirmation: Equatable {
    let matchID: UUID
    let deckID: UUID
    let result: MatchResult
}
