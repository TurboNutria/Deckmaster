import Foundation
import UIKit

nonisolated protocol ImageCaching: Sendable {
    /// Already decoded, so a cell that scrolls back in shows its image at once.
    func cachedImage(for url: URL) -> UIImage?
    /// From memory, then disk, then the network.
    func image(for url: URL) async throws -> UIImage
    /// Bytes on disk.
    func diskUsage() async -> Int
    func removeAll()
}

extension ImageCache: ImageCaching {}
