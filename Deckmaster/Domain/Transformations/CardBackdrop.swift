import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

/// The card's art blurred once into a soft wash, so scrolling only has to
/// stretch a bitmap instead of blurring a view on every frame.
nonisolated enum CardBackdrop {
    nonisolated enum Constants {
        /// In pixels of the low-quality image, about 245 wide.
        static let blurRadius: Float = 10
    }

    @concurrent
    static func make(from image: UIImage) async -> UIImage? {
        guard let input = CIImage(image: image) else { return nil }
        let blur = CIFilter.gaussianBlur()
        // Clamping first keeps the edges from fading to transparent.
        blur.inputImage = input.clampedToExtent()
        blur.radius = Constants.blurRadius
        guard let output = blur.outputImage?.cropped(to: input.extent),
              let cgImage = CIContext().createCGImage(output, from: input.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
