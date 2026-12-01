/// Two devices that add the same card each make a row for it, and iCloud
/// brings both; the same goes for a profile made on each. This folds them
/// into one.
struct MergeSyncedDuplicatesUseCase {
    private enum Constants {
        /// iCloud imports in batches; waiting lets one merge cover a whole sync.
        static let settleDelay = Duration.seconds(2)
    }

    private let collection: any CollectionRepository
    private let profiles: any ProfileRepository
    private let syncedChanges: any SyncedChangesObserving
    private let settleDelay: Duration

    init(
        collection: any CollectionRepository,
        profiles: any ProfileRepository,
        syncedChanges: any SyncedChangesObserving,
        settleDelay: Duration? = nil
    ) {
        self.collection = collection
        self.profiles = profiles
        self.syncedChanges = syncedChanges
        self.settleDelay = settleDelay ?? Constants.settleDelay
    }

    func execute() throws {
        try collection.mergeDuplicates()
        try profiles.mergeDuplicates()
    }

    /// Merges after each round of iCloud changes, until cancelled.
    func watch() async {
        for await _ in syncedChanges.changes() {
            try? await Task.sleep(for: settleDelay)
            guard !Task.isCancelled else { return }
            try? execute()
        }
    }
}
