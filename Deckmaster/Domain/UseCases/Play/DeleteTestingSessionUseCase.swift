import Foundation

/// Deletes the testing session and its matches.
struct DeleteTestingSessionUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(sessionID: UUID) throws {
        try play.deleteTestingSession(sessionID: sessionID)
    }
}
