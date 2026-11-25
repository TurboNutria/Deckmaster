import Foundation
import Observation

@Observable
final class SettingsViewModel {
    let catalog: CatalogUpdater
    /// Bytes on disk; nil until measured.
    private(set) var imageCacheSize: Int?

    private let images: ImageCache

    init(catalog: CatalogUpdater, images: ImageCache) {
        self.catalog = catalog
        self.images = images
    }

    convenience init(dependencies: AppDependencies) {
        self.init(catalog: dependencies.catalogUpdater, images: dependencies.images)
    }

    /// Keeps going if Settings closes: the refresh belongs to the updater.
    func updateCatalog() {
        let catalog = catalog
        Task { await catalog.update() }
    }

    func measureImageCache() async {
        imageCacheSize = await images.diskUsage()
    }

    func clearImageCache() async {
        images.removeAll()
        await measureImageCache()
    }
}
