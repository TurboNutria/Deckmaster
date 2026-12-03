import CoreLocation

/// One location fix for "nearby first". On iOS the service session asks for
/// when-in-use permission the first time and ends once the fix is in; the
/// Mac asks on the first update instead.
nonisolated struct DeviceLocation: LocationProviding {
    private nonisolated enum Constants {
        static let timeout: Duration = .seconds(5)
    }

    func currentCoordinate() async -> CLLocationCoordinate2D? {
        await withTaskGroup(of: CLLocationCoordinate2D?.self) { group in
            group.addTask {
                #if os(iOS)
                let session = CLServiceSession(authorization: .whenInUse)
                defer { session.invalidate() }
                #endif
                do {
                    for try await update in CLLocationUpdate.liveUpdates() {
                        if let location = update.location { return location.coordinate }
                        if update.authorizationDenied || update.authorizationDeniedGlobally || update.authorizationRestricted {
                            return nil
                        }
                    }
                } catch {
                    return nil
                }
                return nil
            }
            group.addTask {
                try? await Task.sleep(for: Constants.timeout)
                return nil
            }
            let first = await group.next() ?? nil
            group.cancelAll()
            return first
        }
    }
}
