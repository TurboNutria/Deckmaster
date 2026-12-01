import CoreData
import Foundation

/// Watches the user data store for writes made outside the app's contexts,
/// which is how iCloud imports arrive. The catalog store's own background
/// saves are left out.
final class StoreRemoteChanges: SyncedChangesObserving {
    func changes() -> AsyncStream<Void> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let task = Task {
                for await notification in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange) {
                    let url = notification.userInfo?[NSPersistentStoreURLKey] as? URL
                    guard url?.deletingPathExtension().lastPathComponent == StoreFactory.userDataName else { continue }
                    continuation.yield()
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
