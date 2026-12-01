import CloudKit
import CoreData
import Observation

/// Follows the sync events SwiftData's CloudKit mirroring posts. Without an
/// account nothing is downloaded, so nothing is pending; a timeout covers a
/// download that never reports back.
@Observable
final class CloudKitImportMonitor: CloudImportMonitoring {
    private enum Constants {
        static let timeout = Duration.seconds(30)
    }

    private(set) var isFirstImportPending: Bool

    /// A nil container means the stores don't sync.
    init(containerIdentifier: String?) {
        isFirstImportPending = containerIdentifier != nil
        guard let containerIdentifier else { return }
        Task { await checkAccount(containerIdentifier) }
        Task { await waitForFirstImport() }
        Task {
            try? await Task.sleep(for: Constants.timeout)
            isFirstImportPending = false
        }
    }

    private func checkAccount(_ identifier: String) async {
        let status = try? await CKContainer(identifier: identifier).accountStatus()
        if status != .available {
            isFirstImportPending = false
        }
    }

    private func waitForFirstImport() async {
        let name = NSPersistentCloudKitContainer.eventChangedNotification
        for await notification in NotificationCenter.default.notifications(named: name) {
            guard isFirstImportPending else { return }
            let key = NSPersistentCloudKitContainer.eventNotificationUserInfoKey
            guard let event = notification.userInfo?[key] as? NSPersistentCloudKitContainer.Event,
                  event.endDate != nil else { continue }
            // A failed setup means no download will follow.
            if event.type == .import || !event.succeeded {
                isFirstImportPending = false
                return
            }
        }
    }
}
