import Foundation
import Observation

@Observable
final class SettingsViewModel {
    /// Bytes on disk; nil until measured.
    private(set) var imageCacheSize: Int?

    private let refreshCatalog: RefreshCatalogUseCase
    private let measureImageCache: MeasureImageCacheUseCase
    private let clearImageCache: ClearImageCacheUseCase

    init(
        refreshCatalog: RefreshCatalogUseCase,
        measureImageCache: MeasureImageCacheUseCase,
        clearImageCache: ClearImageCacheUseCase
    ) {
        self.refreshCatalog = refreshCatalog
        self.measureImageCache = measureImageCache
        self.clearImageCache = clearImageCache
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            refreshCatalog: RefreshCatalogUseCase(updater: dependencies.catalogUpdater),
            measureImageCache: MeasureImageCacheUseCase(images: dependencies.images),
            clearImageCache: ClearImageCacheUseCase(images: dependencies.images)
        )
    }

    var catalogState: CatalogUpdater.State { refreshCatalog.state }
    var catalogLastUpdated: Date? { refreshCatalog.lastUpdated }

    /// Keeps going if Settings closes: the refresh belongs to the updater.
    func updateCatalog() {
        let refreshCatalog = refreshCatalog
        Task { await refreshCatalog.execute() }
    }

    func measureImages() async {
        imageCacheSize = await measureImageCache.execute()
    }

    func clearImages() async {
        clearImageCache.execute()
        await measureImages()
    }
}
