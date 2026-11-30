import Foundation
import Observation

/// New or edited testing session. A new one starts on the last deck played.
@Observable
final class TestingSessionEditorViewModel {
    var draft: TestingSessionDraft
    private(set) var saveError: LocalizedStringResource?
    /// Nil for a new session.
    let sessionID: UUID?

    private let saveSession: SaveTestingSessionUseCase

    init(draft: TestingSessionDraft, sessionID: UUID? = nil, saveSession: SaveTestingSessionUseCase) {
        self.draft = draft
        self.sessionID = sessionID
        self.saveSession = saveSession
    }

    static func new(dependencies: AppDependencies, now: Date = .now) -> TestingSessionEditorViewModel {
        let draft = TestingSessionDraft(name: "", date: now, deckID: try? dependencies.play.lastPlayedDeckID())
        return TestingSessionEditorViewModel(draft: draft, saveSession: SaveTestingSessionUseCase(play: dependencies.play))
    }

    static func edit(_ session: TestingSession, dependencies: AppDependencies) -> TestingSessionEditorViewModel {
        TestingSessionEditorViewModel(
            draft: session.draft,
            sessionID: session.uuid,
            saveSession: SaveTestingSessionUseCase(play: dependencies.play)
        )
    }

    var isNew: Bool { sessionID == nil }
    var canSave: Bool { draft.deckID != nil }

    /// False when it couldn't be saved; the error shows and the sheet stays.
    func save() -> Bool {
        guard canSave else { return false }
        do {
            try saveSession.execute(draft, fallbackName: String(localized: .testingSessionDefaultNameLabel), sessionID: sessionID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
