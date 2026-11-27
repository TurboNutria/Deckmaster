import Observation

/// The root's own work beyond navigation: the launch check for new sets.
@Observable
final class RootViewModel {
    private let refreshCatalog: RefreshCatalogUseCase

    init(refreshCatalog: RefreshCatalogUseCase) {
        self.refreshCatalog = refreshCatalog
    }

    convenience init(dependencies: AppDependencies) {
        self.init(refreshCatalog: RefreshCatalogUseCase(updater: dependencies.catalogUpdater))
    }

    func refreshCatalogIfStale() async {
        await refreshCatalog.execute(onlyIfStale: true)
    }
}
