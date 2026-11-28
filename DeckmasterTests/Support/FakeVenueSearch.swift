import CoreLocation
@testable import Deckmaster

nonisolated final class FakeVenueSearch: VenueSearching {
    let queries = LockedBox<[(String, Bool)]>([])
    let venues = LockedBox<[TournamentVenue]>([TournamentVenue(name: "Card Hub", city: "Madrid", latitude: 40.4, longitude: -3.7)])

    func search(_ query: String, near coordinate: CLLocationCoordinate2D?) async throws -> [TournamentVenue] {
        queries.update { $0.append((query, coordinate != nil)) }
        return venues.value
    }
}

nonisolated final class FakeLocation: LocationProviding {
    let coordinate = LockedBox<CLLocationCoordinate2D?>(nil)
    let asks = LockedBox(0)

    func currentCoordinate() async -> CLLocationCoordinate2D? {
        asks.update { $0 += 1 }
        return coordinate.value
    }
}
