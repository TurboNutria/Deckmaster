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
            kind: kind
        )
    }

    var kind: MatchKind {
        if tournament != nil { return .tournament }
        if testingSession != nil { return .testing }
        return .casual
    }
}

extension Deck {
    /// Every match played with any of its versions.
    var matches: [Match] {
        (versions ?? []).flatMap { $0.matches ?? [] }
    }

    /// Testing matches are kept apart, as in the stats.
    var record: WinLossRecord {
        WinLossRecord(matches.filter { $0.testingSession == nil }.map(\.result))
    }
}
