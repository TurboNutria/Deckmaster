import Foundation

/// Defaults for logging a tournament: which round comes next, and whether
/// a new one starts in progress or already finished.
nonisolated enum TournamentRules {
    /// One after the highest round logged. Rounds may be logged out of
    /// order or deleted, so this is not the count. Nil rounds are ignored.
    static func nextRound(after rounds: [Int?]) -> Int {
        (rounds.compactMap(\.self).max() ?? 0) + 1
    }

    /// A tournament dated before today was logged after the fact, so it
    /// starts finished; one dated today or later starts in progress.
    static func startsFinished(on date: Date, now: Date, calendar: Calendar = .current) -> Bool {
        date < calendar.startOfDay(for: now)
    }

    /// A placing can't be worse than last. Either may be missing.
    static func isPlacingPossible(_ placing: Int?, playerCount: Int?) -> Bool {
        guard let placing = positive(placing), let playerCount = positive(playerCount) else { return true }
        return placing <= playerCount
    }

    /// A placing or player count of zero or less means none was given.
    static func positive(_ value: Int?) -> Int? {
        value.flatMap { $0 > 0 ? $0 : nil }
    }
}
