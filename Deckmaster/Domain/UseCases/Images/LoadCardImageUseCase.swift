import Foundation

struct LoadCardImageUseCase {
    private let images: any ImageCaching

    init(images: any ImageCaching) {
        self.images = images
    }

    /// Only what is already decoded in memory, so it can be shown without waiting.
    func cached(baseURL: URL, quality: CardImageQuality) -> PlatformImage? {
        images.cachedImage(for: TCGdexAssets.cardImage(baseURL, quality: quality))
    }

    func execute(baseURL: URL, quality: CardImageQuality) async throws -> PlatformImage {
        try await images.image(for: TCGdexAssets.cardImage(baseURL, quality: quality))
    }
}
