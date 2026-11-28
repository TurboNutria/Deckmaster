extension Match {
    /// What stats need, as a plain value.
    var summary: MatchSummary {
        MatchSummary(
            id: uuid,
            date: date,
            result: result,
            games: games,
            opponentArchetypeID: opponentArchetypeID,
            opponentArchetypeName: opponentArchetypeName,
            versionNumber: version?.number,
            isCasual: tournament == nil
        )
    }
}

extension Deck {
    /// Every match played with any of its versions.
    var matches: [Match] {
        (versions ?? []).flatMap { $0.matches ?? [] }
    }

    var record: WinLossRecord {
        WinLossRecord(matches.map(\.result))
    }
}
