import Foundation

/// Saves a new or edited testing session. A blank name falls back, and a
/// session needs a deck.
struct SaveTestingSessionUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    /// Creates the session when `sessionID` is nil. Returns its id.
    @discardableResult
    func execute(_ draft: TestingSessionDraft, fallbackName: String, sessionID: UUID? = nil) throws -> UUID {
        guard draft.deckID != nil else { throw PlayRepositoryError.deckRequired }
        var draft = draft
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.name = name.isEmpty ? fallbackName : name
        draft.notes = draft.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let sessionID else { return try play.createTestingSession(draft) }
        try play.updateTestingSession(draft, sessionID: sessionID)
        return sessionID
    }
}
