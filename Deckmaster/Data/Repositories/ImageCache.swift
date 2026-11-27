import Foundation
import UIKit

/// Card and set images: decoded copies in memory, downloads on disk in a `URLCache`.
///
/// TCGdex serves images as immutable, so a copy on disk is used without asking
/// the server again, which also makes images available offline.
nonisolated final class ImageCache: Sendable {
    nonisolated enum Constants {
        static let folderName = "CardImages"
        static let memoryCapacity = 64 << 20
        static let diskCapacity = 1 << 30
        static let decodedImageLimit = 400
    }

    let session: URLSession
    private let directory: URL
    private let cache: URLCache
    // NSCache is thread-safe; it is only not annotated as Sendable.
    private nonisolated(unsafe) let decoded = NSCache<NSURL, UIImage>()

    init(
        directory: URL = .cachesDirectory.appending(path: Constants.folderName),
        memoryCapacity: Int = Constants.memoryCapacity,
        diskCapacity: Int = Constants.diskCapacity
    ) {
        self.directory = directory
        cache = URLCache(memoryCapacity: memoryCapacity, diskCapacity: diskCapacity, directory: directory)
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = cache
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        session = URLSession(configuration: configuration)
        decoded.countLimit = Constants.decodedImageLimit
    }

    func request(for url: URL) -> URLRequest {
        URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
    }

    /// Already decoded, so a cell that scrolls back in shows its image at once.
    func cachedImage(for url: URL) -> UIImage? {
        decoded.object(forKey: url as NSURL)
    }

    /// From memory, then disk, then the network. Decoding happens off the main thread.
    @concurrent
    func image(for url: URL) async throws -> UIImage {
        if let image = cachedImage(for: url) { return image }
        let (data, response) = try await session.data(for: request(for: url))
        if let status = (response as? HTTPURLResponse)?.statusCode, !HTTPStatus.success.contains(status) {
            throw URLError(.badServerResponse)
        }
        guard let image = await UIImage(data: data)?.byPreparingForDisplay() else {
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
