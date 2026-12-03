import Foundation

/// A set's logo or symbol, through the same cache as card art.
struct LoadSetImageUseCase {
    private let images: any ImageCaching

    init(images: any ImageCaching) {
        self.images = images
    }

    /// Only what is already decoded in memory, so it can be shown without waiting.
    func cached(baseURL: URL) -> PlatformImage? {
        images.cachedImage(for: TCGdexAssets.setImage(baseURL))
    }

    func execute(baseURL: URL) async throws -> PlatformImage {
        try await images.image(for: TCGdexAssets.setImage(baseURL))
    }
}
