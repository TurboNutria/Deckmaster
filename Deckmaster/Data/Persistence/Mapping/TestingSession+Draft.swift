extension TestingSession {
    /// The session as its editor edits it.
    var draft: TestingSessionDraft {
        TestingSessionDraft(name: name, date: date, deckID: deckID, isFinished: isFinished, notes: notes)
    }

    /// Its matches' records by version.
    var versionRecords: [TestingVersionRecord] {
        TestingStatsCalculator.versions(in: (matches ?? []).map(\.summary))
    }
}
