import Foundation
import UIKit
@testable import Deckmaster

/// Serves a plain 2 × 3 image for any URL except the failing ones, and logs requests.
nonisolated final class FakeImageCache: ImageCaching {
    let requests = LockedBox<[URL]>([])
    let failing = LockedBox<Set<URL>>([])

    func cachedImage(for url: URL) -> UIImage? { nil }

    func image(for url: URL) async throws -> UIImage {
        requests.update { $0.append(url) }
        if failing.value.contains(url) { throw URLError(.notConnectedToInternet) }
        return UIGraphicsImageRenderer(size: CGSize(width: 2, height: 3)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 3))
        }
    }

    func diskUsage() async -> Int { 0 }
    func removeAll() {}
}
