import Observation

/// The root's own work beyond navigation: the launch checks for new sets
/// and for the week's archetypes.
@Observable
final class RootViewModel {
    private let refreshCatalog: RefreshCatalogUseCase
    private let refreshArchetypes: RefreshArchetypesUseCase

    init(refreshCatalog: RefreshCatalogUseCase, refreshArchetypes: RefreshArchetypesUseCase) {
        self.refreshCatalog = refreshCatalog
        self.refreshArchetypes = refreshArchetypes
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            refreshCatalog: RefreshCatalogUseCase(updater: dependencies.catalogUpdater),
            refreshArchetypes: RefreshArchetypesUseCase(updater: dependencies.archetypeUpdater)
        )
    }

    /// Both run together: neither needs the other.
    func refreshIfStale() async {
        async let catalog: Void = refreshCatalog.execute(onlyIfStale: true)
        async let archetypes: Void = refreshArchetypes.execute(onlyIfStale: true)
        _ = await (catalog, archetypes)
    }
}
