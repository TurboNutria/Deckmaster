import Foundation

/// Ends a testing session in progress.
struct FinishTestingSessionUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(sessionID: UUID) throws {
        try play.finishTestingSession(sessionID: sessionID)
    }
}
