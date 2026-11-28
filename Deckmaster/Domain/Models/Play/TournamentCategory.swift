/// The kind of event. Raw values are persisted, so they must never change.
nonisolated enum TournamentCategory: String, CaseIterable, Codable, Sendable {
    case leagueChallenge
    case leagueCup
    case regional
    case international
    case worlds
    case online

    /// Online tournaments have no venue, so the editor hides it and the map skips them.
    var hasVenue: Bool {
        self != .online
    }
}
