import Observation

/// The root's own work beyond navigation: the launch checks for new sets
/// and for the week's archetypes, and tidying what iCloud brings.
@Observable
final class RootViewModel {
    private let refreshCatalog: RefreshCatalogUseCase
    private let refreshArchetypes: RefreshArchetypesUseCase
    private let mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase

    init(
        refreshCatalog: RefreshCatalogUseCase,
        refreshArchetypes: RefreshArchetypesUseCase,
        mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase
    ) {
        self.refreshCatalog = refreshCatalog
        self.refreshArchetypes = refreshArchetypes
        self.mergeSyncedDuplicates = mergeSyncedDuplicates
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            refreshCatalog: RefreshCatalogUseCase(updater: dependencies.catalogUpdater),
            refreshArchetypes: RefreshArchetypesUseCase(updater: dependencies.archetypeUpdater),
            mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase(
                collection: dependencies.collection,
                profiles: dependencies.profiles,
                syncedChanges: dependencies.syncedChanges
            )
        )
    }

    /// Both run together: neither needs the other.
    func refreshIfStale() async {
        async let catalog: Void = refreshCatalog.execute(onlyIfStale: true)
        async let archetypes: Void = refreshArchetypes.execute(onlyIfStale: true)
        _ = await (catalog, archetypes)
    }

    /// Duplicates can arrive while the app is closed, so this runs on every
    /// return to the foreground as well as after each sync.
    func mergeDuplicates() {
        try? mergeSyncedDuplicates.execute()
    }

    func watchSyncedChanges() async {
        await mergeSyncedDuplicates.watch()
    }
}
