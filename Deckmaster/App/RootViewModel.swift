import Observation

/// The root's own work beyond navigation: the launch checks for new sets
/// and for the week's archetypes, tidying what iCloud brings, and keeping
/// Spotlight and Siri up to date with the decks.
@Observable
final class RootViewModel {
    private let refreshCatalog: RefreshCatalogUseCase
    private let refreshArchetypes: RefreshArchetypesUseCase
    private let mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase
    private let indexDecks: IndexDecksUseCase?

    /// Without `indexDecks`, nothing reaches Spotlight (tests and previews).
    init(
        refreshCatalog: RefreshCatalogUseCase,
        refreshArchetypes: RefreshArchetypesUseCase,
        mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase,
        indexDecks: IndexDecksUseCase? = nil
    ) {
        self.refreshCatalog = refreshCatalog
        self.refreshArchetypes = refreshArchetypes
        self.mergeSyncedDuplicates = mergeSyncedDuplicates
        self.indexDecks = indexDecks
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            refreshCatalog: RefreshCatalogUseCase(updater: dependencies.catalogUpdater),
            refreshArchetypes: RefreshArchetypesUseCase(updater: dependencies.archetypeUpdater),
            mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase(
                collection: dependencies.collection,
                profiles: dependencies.profiles,
                syncedChanges: dependencies.syncedChanges
            ),
            indexDecks: IndexDecksUseCase(shortcuts: dependencies.shortcuts, indexer: dependencies.deckIndexer)
        )
    }

    /// Run whenever the decks change.
    func reindexDecks() async {
        await indexDecks?.execute()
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
