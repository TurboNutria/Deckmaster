import Foundation
import UIKit

struct LoadCardImageUseCase {
    private let images: any ImageCaching

    init(images: any ImageCaching) {
        self.images = images
    }

    /// Only what is already decoded in memory, so it can be shown without waiting.
    func cached(baseURL: URL, quality: CardImageQuality) -> UIImage? {
        images.cachedImage(for: TCGdexAssets.cardImage(baseURL, quality: quality))
    }

    func execute(baseURL: URL, quality: CardImageQuality) async throws -> UIImage {
        try await images.image(for: TCGdexAssets.cardImage(baseURL, quality: quality))
    }
}
