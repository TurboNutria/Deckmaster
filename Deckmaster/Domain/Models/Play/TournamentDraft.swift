import Foundation

/// What the tournament editor edits, for a new tournament or an existing one.
nonisolated struct TournamentDraft: Hashable, Sendable {
    var name: String
    var date: Date
    var category: TournamentCategory
    /// Dropped for online tournaments.
    var venue: TournamentVenue?
    var deckID: UUID?
    /// Nil plays the deck's current version.
    var versionNumber: Int?
    var isFinished = false
    var placing: Int?
    var playerCount: Int?
    var notes = ""

    init(
        name: String,
        date: Date,
        category: TournamentCategory,
        venue: TournamentVenue? = nil,
        deckID: UUID? = nil,
        versionNumber: Int? = nil,
        isFinished: Bool = false,
        placing: Int? = nil,
        playerCount: Int? = nil,
        notes: String = ""
    ) {
        self.name = name
        self.date = date
        self.category = category
        self.venue = venue
        self.deckID = deckID
        self.versionNumber = versionNumber
        self.isFinished = isFinished
        self.placing = placing
        self.playerCount = playerCount
        self.notes = notes
    }
}
