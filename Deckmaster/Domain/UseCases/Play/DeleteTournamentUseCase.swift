import Foundation

/// Deletes the tournament and its rounds.
struct DeleteTournamentUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(tournamentID: UUID) throws {
        try play.deleteTournament(tournamentID: tournamentID)
    }
}
