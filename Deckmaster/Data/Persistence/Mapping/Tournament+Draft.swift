extension Tournament {
    /// The tournament as its editor edits it.
    var draft: TournamentDraft {
        TournamentDraft(
            name: name,
            date: date,
            category: category,
            venue: venueName.map { TournamentVenue(name: $0, city: city, latitude: latitude, longitude: longitude) },
            deckID: deckID,
            versionNumber: version?.number,
            isFinished: isFinished,
            placing: placing,
            playerCount: playerCount,
            notes: notes
        )
    }
}
