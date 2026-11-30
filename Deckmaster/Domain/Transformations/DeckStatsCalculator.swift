import Foundation

/// Works out a deck's stats from its matches. Nothing is stored: matches
/// are the only source, so a match logged on another device just counts.
/// Testing matches never count here; `TestingStatsCalculator` has them.
nonisolated enum DeckStatsCalculator {
    nonisolated enum Constants {
        static let matchesForMatchupWinRate = 5
        static let recentResultCount = 5
    }

    static func stats(for matches: [MatchSummary], filter: DeckStatsFilter = DeckStatsFilter()) -> DeckStats {
        let counted = matches
            .filter { $0.kind != .testing }
            .filter { filter.includesCasual || $0.kind != .casual }
            .filter { filter.versionNumber == nil || $0.versionNumber == filter.versionNumber }
            // Same date in either order would reshuffle the trend; the id keeps it stable.
            .sorted { ($0.date, $0.id.uuidString) < ($1.date, $1.id.uuidString) }
        guard !counted.isEmpty else { return .empty }

        var running = WinLossRecord()
        var trend: [DeckStats.TrendPoint] = []
        for match in counted {
            running.add(match.result)
            trend.append(DeckStats.TrendPoint(date: match.date, winRate: running.winRate ?? 0, versionNumber: match.versionNumber))
        }

        let games = counted.flatMap(\.games)
        return DeckStats(
            record: running,
            trend: trend,
            goingFirst: WinLossRecord(games.filter { $0.wentFirst == true }.map(\.result)),
            goingSecond: WinLossRecord(games.filter { $0.wentFirst == false }.map(\.result)),
            matchups: matchups(in: counted),
            recentResults: counted.suffix(Constants.recentResultCount).map(\.result),
            lastPlayedAt: counted.last?.date
        )
    }

    /// `matches` is sorted oldest first.
    private static func matchups(in matches: [MatchSummary]) -> [DeckStats.Matchup] {
        // An archetype from before the cache had ids is still told apart by name.
        let groups = Dictionary(grouping: matches) { $0.opponentArchetypeID ?? $0.opponentArchetypeName }
        return groups.map { key, group in
            let record = WinLossRecord(group.map(\.result))
            return DeckStats.Matchup(
                archetypeID: key == nil ? nil : group.last?.opponentArchetypeID,
                name: group.last?.opponentArchetypeName,
                record: record,
                showsWinRate: record.total >= Constants.matchesForMatchupWinRate
            )
        }
        .sorted { lhs, rhs in
            let lhsUnnoted = lhs.archetypeID == nil && lhs.name == nil
            let rhsUnnoted = rhs.archetypeID == nil && rhs.name == nil
            if lhsUnnoted != rhsUnnoted { return rhsUnnoted }
            if lhs.record.total != rhs.record.total { return lhs.record.total > rhs.record.total }
            return (lhs.name ?? "").localizedStandardCompare(rhs.name ?? "") == .orderedAscending
        }
    }
}
