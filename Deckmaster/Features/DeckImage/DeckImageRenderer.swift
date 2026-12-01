import SwiftUI

/// Draws the canvas into a bitmap: 400 points at 3× gives a 1200-pixel-wide
/// image, sharp on any phone and small enough to send.
enum DeckImageRenderer {
    enum Constants {
        static let width: CGFloat = 400
        static let scale: CGFloat = 3
    }

    static func render(content: DeckImageContent, images: [URL: UIImage], includesRecord: Bool) -> UIImage? {
        let canvas = DeckImageCanvas(content: content, images: images, includesRecord: includesRecord)
            .frame(width: Constants.width)
            // The same look whatever the device is set to.
            .environment(\.colorScheme, .dark)
        let renderer = ImageRenderer(content: canvas)
        renderer.scale = Constants.scale
        return renderer.uiImage
    }
}
