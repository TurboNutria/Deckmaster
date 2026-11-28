/// Where a tournament was played, as a MapKit search returned it.
nonisolated struct TournamentVenue: Hashable, Sendable {
    var name: String
    var city: String?
    var latitude: Double?
    var longitude: Double?
}
