import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Photos from the library can be tens of megabytes; the avatar is stored
/// as a small square JPEG, which also keeps the iCloud record light.
nonisolated enum AvatarPhoto {
    nonisolated enum Constants {
        static let side = 512
        static let jpegQuality: CGFloat = 0.8
        /// Decoding no larger than this keeps memory low and still leaves room to crop.
        static let decodeMaxPixels = 2048
        static let bitsPerComponent = 8
        /// Halves the overflow so the crop is centred.
        static let centering: CGFloat = 2
    }

    /// Center-crops to a square of `side` pixels.
    @concurrent
    static func prepare(_ data: Data) async -> Data? {
        // Applies the photo's orientation and keeps the decode small.
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Constants.decodeMaxPixels,
        ] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, .zero, options),
              image.width > 0, image.height > 0,
              let context = CGContext(
                  data: nil,
                  width: Constants.side,
                  height: Constants.side,
                  bitsPerComponent: Constants.bitsPerComponent,
                  bytesPerRow: .zero,
                  space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
              ) else { return nil }
        let side = CGFloat(Constants.side)
        let scale = side / CGFloat(min(image.width, image.height))
        let drawn = CGSize(width: CGFloat(image.width) * scale, height: CGFloat(image.height) * scale)
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(
            x: (side - drawn.width) / Constants.centering,
            y: (side - drawn.height) / Constants.centering,
            width: drawn.width,
            height: drawn.height
        ))
        guard let square = context.makeImage() else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, square, [kCGImageDestinationLossyCompressionQuality: Constants.jpegQuality] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }
}
