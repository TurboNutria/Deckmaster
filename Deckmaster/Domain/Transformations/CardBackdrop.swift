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

    /// A binder's cover cards laid out as the cover shows them, then blurred.
    /// Images not loaded are left out.
    @concurrent
    static func makeCover(from images: [UIImage]) async -> UIImage? {
        guard let first = images.first else { return nil }
        guard images.count > 1 else { return await make(from: first) }
        let cells = coverCells(count: images.count, cardSize: first.size)
        let canvas = cells.reduce(CGRect.null) { $0.union($1) }
        let format = UIGraphicsImageRendererFormat()
        format.scale = first.scale
        let composed = UIGraphicsImageRenderer(size: canvas.size, format: format).image { context in
            for (image, cell) in zip(images, cells) {
                context.cgContext.saveGState()
                context.cgContext.clip(to: cell)
                image.draw(in: aspectFilling(image.size, in: cell))
                context.cgContext.restoreGState()
            }
        }
        return await make(from: composed)
    }

    /// Where each card goes, edge to edge: two sit side by side, and three
    /// or four make a 2 × 2 grid, the third spanning the bottom row when
    /// there's no fourth so the wash has no hole.
    static func coverCells(count: Int, cardSize: CGSize) -> [CGRect] {
        let width = cardSize.width
        let height = cardSize.height
        switch count {
        case ...0:
            return []
        case 1:
            return [CGRect(origin: .zero, size: cardSize)]
        case 2:
            return [
                CGRect(x: .zero, y: .zero, width: width, height: height),
                CGRect(x: width, y: .zero, width: width, height: height),
            ]
        default:
            let top = [
                CGRect(x: .zero, y: .zero, width: width, height: height),
                CGRect(x: width, y: .zero, width: width, height: height),
            ]
            let bottom = count == 3
                ? [CGRect(x: .zero, y: height, width: width * 2, height: height)]
                : [
                    CGRect(x: .zero, y: height, width: width, height: height),
                    CGRect(x: width, y: height, width: width, height: height),
                ]
            return top + bottom
        }
    }

    /// Fills `cell` keeping the image's proportions; the clip trims the rest.
    private static func aspectFilling(_ size: CGSize, in cell: CGRect) -> CGRect {
        guard size.width > .zero, size.height > .zero else { return cell }
        let scale = max(cell.width / size.width, cell.height / size.height)
        let fitted = CGSize(width: size.width * scale, height: size.height * scale)
        return CGRect(
            x: cell.midX - fitted.width / 2,
            y: cell.midY - fitted.height / 2,
            width: fitted.width,
            height: fitted.height
        )
    }
}
