import CoreLocation

nonisolated protocol LocationProviding: Sendable {
    /// Asks for permission the first time. Nil when it's refused or no fix
    /// comes in time; callers carry on without it.
    func currentCoordinate() async -> CLLocationCoordinate2D?
}
