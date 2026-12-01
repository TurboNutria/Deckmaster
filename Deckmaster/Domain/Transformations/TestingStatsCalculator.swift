/// Records by deck version for testing sessions, and which version a new
/// testing match starts on.
nonisolated enum TestingStatsCalculator {
    /// Oldest version first, so a session reads as it went; matches of a
    /// deleted deck last.
    static func versions(in matches: [MatchSummary]) -> [TestingVersionRecord] {
        Dictionary(grouping: matches, by: \.versionNumber)
            .map { number, group in
                let record = WinLossRecord(group.map(\.result))
                return TestingVersionRecord(
                    versionNumber: number,
                    record: record,
                    showsWinRate: record.total >= DeckStatsCalculator.Constants.matchesForMatchupWinRate
                )
            }
            .sorted { lhs, rhs in
                switch (lhs.versionNumber, rhs.versionNumber) {
                case let (left?, right?): left < right
                case (.some, nil): true
                case (nil, _): false
                }
            }
    }

    /// The version of the session's last match, so going back to an older
    /// list sticks; once a newer list is made after it, the current one.
    /// Nil means the current version, as in `MatchDraft`.
    static func defaultVersion(_ defaults: TestingSessionDefaults) -> Int? {
        guard let lastLogged = defaults.lastLogged, let current = defaults.current else { return nil }
        guard lastLogged.number != current.number, current.date <= lastLogged.date else { return nil }
        return lastLogged.number
    }
}
