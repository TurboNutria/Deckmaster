import Foundation

struct DeleteMatchUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(matchID: UUID) throws {
        try play.deleteMatch(matchID: matchID)
    }
}
