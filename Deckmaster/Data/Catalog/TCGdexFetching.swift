nonisolated protocol TCGdexFetching: Sendable {
    func seriesList() async throws -> [TCGdexSeriesBrief]
    func series(id: String) async throws -> TCGdexSeries
    func set(id: String) async throws -> TCGdexSet
    func card(id: String) async throws -> TCGdexCard
}
