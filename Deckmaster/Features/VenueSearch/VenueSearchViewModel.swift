import CoreLocation
import Foundation
import Observation

/// Searches venues as the person types, nearby first once a location fix is in.
@Observable
final class VenueSearchViewModel {
    private(set) var results: [TournamentVenue] = []
    private(set) var searchError: LocalizedStringResource?

    private let searchVenues: SearchVenuesUseCase
    private var coordinate: CLLocationCoordinate2D?
    private var hasAskedForLocation = false

    init(searchVenues: SearchVenuesUseCase) {
        self.searchVenues = searchVenues
    }

    convenience init(dependencies: AppDependencies) {
        self.init(searchVenues: SearchVenuesUseCase(venues: dependencies.venues, location: dependencies.location))
    }

    /// Asks for the location once, when the first search is typed, so the
    /// prompt doesn't cover the screen before the person has started.
    func search(_ query: String) async {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            results = []
            return
        }
        if !hasAskedForLocation {
            hasAskedForLocation = true
            coordinate = await searchVenues.currentCoordinate()
        }
        do {
            let found = try await searchVenues.execute(query, near: coordinate)
            guard !Task.isCancelled else { return }
            results = found
            searchError = nil
        } catch {
            guard !Task.isCancelled else { return }
            results = []
            searchError = userMessage(for: error)
        }
    }
}
