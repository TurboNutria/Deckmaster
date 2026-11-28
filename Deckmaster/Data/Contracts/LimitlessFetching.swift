nonisolated protocol LimitlessFetching: Sendable {
    func tournaments(format: GameFormat, limit: Int) async throws -> [LimitlessTournament]
    func standings(tournamentID: String) async throws -> [LimitlessStanding]
}
