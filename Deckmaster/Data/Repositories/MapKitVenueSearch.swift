import CoreLocation
import MapKit

/// Venue search through MapKit: points of interest and addresses.
nonisolated struct MapKitVenueSearch: VenueSearching {
    private nonisolated enum Constants {
        /// How far around the person "nearby" reaches.
        static let nearbyRadius: CLLocationDistance = 50_000
    }

    func search(_ query: String, near coordinate: CLLocationCoordinate2D?) async throws -> [TournamentVenue] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.resultTypes = [.pointOfInterest, .address]
        if let coordinate {
            request.region = MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: Constants.nearbyRadius,
                longitudinalMeters: Constants.nearbyRadius
            )
        }
        let response = try await MKLocalSearch(request: request).start()
        return response.mapItems.compactMap { item in
            guard let name = item.name else { return nil }
            return TournamentVenue(
                name: name,
                city: item.addressRepresentations?.cityName,
                latitude: item.location.coordinate.latitude,
                longitude: item.location.coordinate.longitude
            )
        }
    }
}
