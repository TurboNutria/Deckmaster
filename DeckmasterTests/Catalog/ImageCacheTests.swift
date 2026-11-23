import Foundation
import Testing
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
        let cache = ImageCache(directory: .temporaryDirectory.appending(path: "ImageCacheTests-\(UUID().uuidString)"))
        let url = try #require(URL(string: "https://assets.tcgdex.net/en/sv/sv02/185/high.webp"))

        #expect(cache.request(for: url).cachePolicy == .returnCacheDataElseLoad)
        #expect(cache.session.configuration.requestCachePolicy == .returnCacheDataElseLoad)
    }
}
