import Foundation
import Synchronization

/// Card and set images: decoded copies in memory, downloads on disk in a `URLCache`.
///
/// TCGdex serves images as immutable, so a copy on disk is used without asking
/// the server again, which also makes images available offline.
///
/// Each image downloads once however many views ask for it, and the download
/// finishes even if the view that started it goes away: a lazy grid starts
/// cells it drops a moment later, and SwiftUI can cancel a cell's task while
/// the cell still shows. A dropped connection or a busy server gets retried.
nonisolated final class ImageCache: Sendable {
    nonisolated enum Constants {
        static let folderName = "CardImages"
        static let memoryCapacity = 64 << 20
        static let diskCapacity = 1 << 30
        static let decodedImageLimit = 400
        /// Tries per image when the error can pass, such as a dropped connection.
        static let attempts = 3
        /// Waited before the second try; each later try waits one more of these.
        static let retryDelay: Duration = .seconds(1)
        static let transientErrors: Set<URLError.Code> = [
            .timedOut, .networkConnectionLost, .notConnectedToInternet, .cannotConnectToHost,
            .cannotFindHost, .dnsLookupFailed, .secureConnectionFailed, .resourceUnavailable,
        ]
    }

    let session: URLSession
    private let directory: URL
    private let cache: URLCache
    private let retryDelay: Duration
    private let downloads = Mutex<[URL: Task<PlatformImage, any Error>]>([:])
    // NSCache is thread-safe; it is only not annotated as Sendable.
    private nonisolated(unsafe) let decoded = NSCache<NSURL, PlatformImage>()

    init(
        directory: URL = .cachesDirectory.appending(path: Constants.folderName),
        memoryCapacity: Int = Constants.memoryCapacity,
        diskCapacity: Int = Constants.diskCapacity,
        retryDelay: Duration = Constants.retryDelay,
        configuration: URLSessionConfiguration = .default
    ) {
        self.directory = directory
        self.retryDelay = retryDelay
        cache = URLCache(memoryCapacity: memoryCapacity, diskCapacity: diskCapacity, directory: directory)
        configuration.urlCache = cache
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        session = URLSession(configuration: configuration)
        decoded.countLimit = Constants.decodedImageLimit
    }

    func request(for url: URL) -> URLRequest {
        URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
    }

    /// Already decoded, so a cell that scrolls back in shows its image at once.
    func cachedImage(for url: URL) -> PlatformImage? {
        decoded.object(forKey: url as NSURL)
    }

    /// From memory, then disk, then the network. Decoding happens off the main thread.
    ///
    /// Waits for the shared download even if the caller is cancelled, so a view
    /// whose task SwiftUI cancels still gets its image.
    @concurrent
    func image(for url: URL) async throws -> PlatformImage {
        if let image = cachedImage(for: url) { return image }
        let download = downloads.withLock { downloads in
            if let running = downloads[url] { return running }
            let started = Task { try await self.download(url) }
            downloads[url] = started
            return started
        }
        return try await download.value
    }

    @concurrent
    private func download(_ url: URL) async throws -> PlatformImage {
        defer { downloads.withLock { $0[url] = nil } }
        for attempt in 1..<Constants.attempts {
            do {
                return try await fetch(url)
            } catch let error as URLError where Constants.transientErrors.contains(error.code) {
                try await Task.sleep(for: retryDelay * attempt)
            }
        }
        return try await fetch(url)
    }

    @concurrent
    private func fetch(_ url: URL) async throws -> PlatformImage {
        let (data, response) = try await session.data(for: request(for: url))
        if let status = (response as? HTTPURLResponse)?.statusCode, !HTTPStatus.success.contains(status) {
            let serverIsBusy = status == HTTPStatus.tooManyRequests || status >= HTTPStatus.firstServerError
            throw URLError(serverIsBusy ? .resourceUnavailable : .badServerResponse)
        }
        guard let image = await PlatformImage.decoded(from: data) else {
            throw URLError(.cannotDecodeContentData)
        }
        decoded.setObject(image, forKey: url as NSURL)
        return image
    }

    /// Bytes on disk, for Settings. Measured on the folder: `URLCache.currentDiskUsage`
    /// still reports the old size for a while after clearing.
    @concurrent
    func diskUsage() async -> Int {
        let keys: Set<URLResourceKey> = [.totalFileAllocatedSizeKey, .isRegularFileKey]
        guard let files = FileManager.default.enumerator(at: directory, includingPropertiesForKeys: Array(keys)) else { return 0 }
        var total = 0
        while let file = files.nextObject() as? URL {
            guard let values = try? file.resourceValues(forKeys: keys), values.isRegularFile == true else { continue }
            total += values.totalFileAllocatedSize ?? 0
        }
        return total
    }

    func removeAll() {
        cache.removeAllCachedResponses()
        decoded.removeAllObjects()
    }
}
