import Foundation

/// What the testing session editor edits, for a new session or an existing one.
nonisolated struct TestingSessionDraft: Hashable, Sendable {
    var name: String
    var date: Date
    /// Required to save. Fixed once the session has matches.
    var deckID: UUID?
    var isFinished = false
    var notes = ""

    init(name: String, date: Date, deckID: UUID? = nil, isFinished: Bool = false, notes: String = "") {
        self.name = name
        self.date = date
        self.deckID = deckID
        self.isFinished = isFinished
        self.notes = notes
    }
}
