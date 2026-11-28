import CoreLocation
import Foundation

/// Finds venues, nearby first when the person allows location. The location
/// is asked once per search screen, through `nearby`.
struct SearchVenuesUseCase {
    private let venues: any VenueSearching
    private let location: any LocationProviding

    init(venues: any VenueSearching, location: any LocationProviding) {
        self.venues = venues
        self.location = location
    }

    func currentCoordinate() async -> CLLocationCoordinate2D? {
        await location.currentCoordinate()
    }

    func execute(_ query: String, near coordinate: CLLocationCoordinate2D?) async throws -> [TournamentVenue] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return try await venues.search(trimmed, near: coordinate)
    }
}
