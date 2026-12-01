@testable import Deckmaster

final class FakeCloudImportMonitor: CloudImportMonitoring {
    var isFirstImportPending: Bool

    init(isFirstImportPending: Bool = false) {
        self.isFirstImportPending = isFirstImportPending
    }
}
