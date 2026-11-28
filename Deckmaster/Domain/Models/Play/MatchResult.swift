/// How a match or a single game ended. Raw values are persisted, so they must never change.
nonisolated enum MatchResult: String, CaseIterable, Codable, Sendable {
    case win
    case loss
    /// Includes intentional draws.
    case tie
}
