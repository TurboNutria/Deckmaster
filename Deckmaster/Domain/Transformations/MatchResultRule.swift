/// A match's result follows from its games when they were entered:
/// more games won is a win, more lost is a loss, otherwise a tie.
nonisolated enum MatchResultRule {
    /// Nil without games, so the trainer picks the result by hand.
    static func result(from games: [GameRecord]) -> MatchResult? {
        guard !games.isEmpty else { return nil }
        let record = WinLossRecord(games.map(\.result))
        if record.wins > record.losses { return .win }
        if record.losses > record.wins { return .loss }
        return .tie
    }
}
