import CoreLocation

nonisolated protocol VenueSearching: Sendable {
    /// Places matching `query`, the ones near `coordinate` first when given.
    func search(_ query: String, near coordinate: CLLocationCoordinate2D?) async throws -> [TournamentVenue]
}
