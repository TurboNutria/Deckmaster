import UIKit

/// Photos from the library can be tens of megabytes; the avatar is stored
/// as a small square JPEG, which also keeps the iCloud record light.
nonisolated enum AvatarPhoto {
    nonisolated enum Constants {
        static let side: CGFloat = 512
        static let jpegQuality: CGFloat = 0.8
        /// Renders in pixels, so `side` points are `side` pixels.
        static let renderScale: CGFloat = 1
        /// Halves the overflow so the crop is centred.
        static let centering: CGFloat = 2
    }

    /// Center-crops to a square and scales to `side` points at scale 1.
    @concurrent
    static func prepare(_ data: Data) async -> Data? {
        guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else { return nil }
        let side = Constants.side
        let scale = side / min(image.size.width, image.size.height)
        let drawn = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = Constants.renderScale
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)
        let square = renderer.image { _ in
            image.draw(in: CGRect(x: (side - drawn.width) / Constants.centering, y: (side - drawn.height) / Constants.centering, width: drawn.width, height: drawn.height))
        }
        return square.jpegData(compressionQuality: Constants.jpegQuality)
    }
}
