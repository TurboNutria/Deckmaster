/// Where a match was played. Worked out from its links, never stored.
nonisolated enum MatchKind: Hashable, Sendable {
    case casual
    case tournament
    /// Part of a testing session. Kept out of the main stats.
    case testing
}
