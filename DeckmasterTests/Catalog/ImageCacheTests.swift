import Foundation
import Testing
import UIKit
@testable import Deckmaster

struct ImageCacheTests {
    @Test func buildsTCGdexImageURLs() throws {
        let base = try #require(URL(string: "https://assets.tcgdex.net/en/sv/sv02/185"))
        #expect(TCGdexAssets.cardImage(base).absoluteString == "https://assets.tcgdex.net/en/sv/sv02/185/high.webp")
        #expect(TCGdexAssets.cardImage(base, quality: .low).lastPathComponent == "low.webp")

        let logo = try #require(URL(string: "https://assets.tcgdex.net/en/sv/sv02/logo"))
        #expect(TCGdexAssets.setImage(logo).lastPathComponent == "logo.webp")
    }

    @Test func requestsPreferTheCachedCopy() throws {
        let cache = ImageCache(directory: temporaryFolder())
        let url = try #require(URL(string: "https://assets.tcgdex.net/en/sv/sv02/185/high.webp"))

        #expect(cache.request(for: url).cachePolicy == .returnCacheDataElseLoad)
        #expect(cache.session.configuration.requestCachePolicy == .returnCacheDataElseLoad)
    }

    @Test func diskUsageCountsTheFilesInTheFolder() async throws {
        let folder = temporaryFolder()
        let cache = ImageCache(directory: folder)
        let before = await cache.diskUsage()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data(count: 64_000).write(to: folder.appending(path: "image"))

        #expect(await cache.diskUsage() >= before + 64_000)
    }

    @Test func aLoadedImageIsKeptDecodedInMemory() async throws {
        let cache = ImageCache(directory: temporaryFolder())
        let file = temporaryFolder().appending(path: "card.png")
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try samplePNG().write(to: file)
        #expect(cache.cachedImage(for: file) == nil)

        let image = try await cache.image(for: file)
        try FileManager.default.removeItem(at: file)

        #expect(image.size == CGSize(width: 63, height: 88))
        #expect(cache.cachedImage(for: file) != nil)
        #expect(try await cache.image(for: file).size == image.size)
    }

    @Test func dataThatIsNotAnImageFails() async throws {
        let cache = ImageCache(directory: temporaryFolder())
        let file = temporaryFolder().appending(path: "broken.png")
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not an image".utf8).write(to: file)

        await #expect(throws: URLError.self) {
            try await cache.image(for: file)
        }
    }

    private func temporaryFolder() -> URL {
        .temporaryDirectory.appending(path: "ImageCacheTests-\(UUID().uuidString)")
    }

    private func samplePNG() throws -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 63, height: 88), format: format).image { context in
            UIColor.systemGreen.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 63, height: 88))
        }
        return try #require(image.pngData())
    }
}
