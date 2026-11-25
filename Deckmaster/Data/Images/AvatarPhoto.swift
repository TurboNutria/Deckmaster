import UIKit

/// Photos from the library can be tens of megabytes; the avatar is stored
/// as a small square JPEG, which also keeps the iCloud record light.
nonisolated enum AvatarPhoto {
    static let side: CGFloat = 512

    /// Center-crops to a square and scales to `side` points at scale 1.
    @concurrent
    static func prepare(_ data: Data) async -> Data? {
        guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else { return nil }
        let scale = side / min(image.size.width, image.size.height)
        let drawn = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)
        let square = renderer.image { _ in
            image.draw(in: CGRect(x: (side - drawn.width) / 2, y: (side - drawn.height) / 2, width: drawn.width, height: drawn.height))
        }
        return square.jpegData(compressionQuality: 0.8)
    }
}
