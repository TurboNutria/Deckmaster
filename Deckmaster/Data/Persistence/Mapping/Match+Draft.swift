extension Match {
    /// The match as the Log match sheet edits it.
    var draft: MatchDraft {
        MatchDraft(
            date: date,
            result: result,
            games: games,
            opponentArchetypeID: opponentArchetypeID,
            opponentArchetypeName: opponentArchetypeName,
            notes: notes,
            deckID: deckID,
            versionNumber: version?.number,
            tournamentID: tournament?.uuid,
            testingSessionID: testingSession?.uuid,
            round: round
        )
    }
}
