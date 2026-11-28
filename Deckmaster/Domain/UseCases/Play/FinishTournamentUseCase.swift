import Foundation

/// Ends a tournament in progress. Placing and players are both optional.
struct FinishTournamentUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(tournamentID: UUID, placing: Int?, playerCount: Int?) throws {
        try play.finishTournament(
            tournamentID: tournamentID,
            placing: TournamentRules.positive(placing),
            playerCount: TournamentRules.positive(playerCount)
        )
    }
}
