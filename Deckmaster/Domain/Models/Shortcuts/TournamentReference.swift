import Foundation

/// A tournament a match from Siri joins as its next round.
nonisolated struct TournamentReference: Hashable, Sendable {
    let id: UUID
    let name: String
}
