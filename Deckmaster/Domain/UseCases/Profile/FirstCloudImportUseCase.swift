/// Tells onboarding whether a profile may still arrive from another device.
struct FirstCloudImportUseCase {
    private let monitor: any CloudImportMonitoring

    init(monitor: any CloudImportMonitoring) {
        self.monitor = monitor
    }

    var isPending: Bool { monitor.isFirstImportPending }
}
