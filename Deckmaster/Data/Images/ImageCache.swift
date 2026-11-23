import Foundation

/// Card and set images, cached on disk by `URLCache`.
///
/// Views load them with `AsyncImage(request:)` under
/// `.asyncImageURLSession(imageCache.session)`. TCGdex serves images as
/// immutable, so a cached copy is used without asking the server again,
/// which also makes them available offline.
nonisolated struct ImageCache: Sendable {
    let session: URLSession
    private let cache: URLCache

    init(
        directory: URL = .cachesDirectory.appending(path: "CardImages"),
        memoryCapacity: Int = 64 << 20,
        diskCapacity: Int = 1 << 30
    ) {
        cache = URLCache(memoryCapacity: memoryCapacity, diskCapacity: diskCapacity, directory: directory)
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = cache
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        session = URLSession(configuration: configuration)
    }

    func request(for url: URL) -> URLRequest {
        URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
    }

    /// Bytes on disk, for Settings.
    var diskUsage: Int {
        cache.currentDiskUsage
    }

    func removeAll() {
        cache.removeAllCachedResponses()
    }
}
