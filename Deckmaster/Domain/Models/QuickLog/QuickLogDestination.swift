import Foundation

/// Where a match logged from the menu bar goes.
nonisolated enum QuickLogDestination: Hashable, Sendable {
    case testing(TestingSessionReference)
    /// As the tournament's next round.
    case tournament(TournamentReference)
    case casual
}
