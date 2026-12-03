import Foundation

nonisolated protocol ImageCaching: Sendable {
    /// Already decoded, so a cell that scrolls back in shows its image at once.
    func cachedImage(for url: URL) -> PlatformImage?
    /// From memory, then disk, then the network.
    func image(for url: URL) async throws -> PlatformImage
    /// Bytes on disk.
    func diskUsage() async -> Int
    func removeAll()
}

extension ImageCache: ImageCaching {}
