import ImageIO
import SwiftUI
#if canImport(UIKit)
import UIKit

typealias PlatformImage = UIImage
#else
import AppKit

typealias PlatformImage = NSImage
#endif

nonisolated extension PlatformImage {
    /// A bitmap at one point per pixel, as drawn images and renders come out.
    convenience init(bitmap: CGImage) {
        #if canImport(UIKit)
        self.init(cgImage: bitmap)
        #else
        self.init(cgImage: bitmap, size: .zero)
        #endif
    }

    /// The pixels behind the image, for Core Graphics and Core Image.
    var bitmap: CGImage? {
        #if canImport(UIKit)
        cgImage
        #else
        cgImage(forProposedRect: nil, context: nil, hints: nil)
        #endif
    }

    var pngRepresentation: Data? {
        #if canImport(UIKit)
        pngData()
        #else
        guard let bitmap else { return nil }
        return NSBitmapImageRep(cgImage: bitmap).representation(using: .png, properties: [:])
        #endif
    }

    /// Decoded now rather than on first draw, so scrolling doesn't stall on it.
    /// If it can't be decoded ahead, it is drawn as it is rather than lost.
    @concurrent
    static func decoded(from data: Data) async -> PlatformImage? {
        #if canImport(UIKit)
        guard let image = UIImage(data: data) else { return nil }
        return await image.byPreparingForDisplay() ?? image
        #else
        let options = [kCGImageSourceShouldCacheImmediately: true] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let bitmap = CGImageSourceCreateImageAtIndex(source, .zero, options) else { return nil }
        return PlatformImage(bitmap: bitmap)
        #endif
    }
}

extension Image {
    init(platformImage: PlatformImage) {
        #if canImport(UIKit)
        self.init(uiImage: platformImage)
        #else
        self.init(nsImage: platformImage)
        #endif
    }
}

extension ImageRenderer {
    @MainActor var platformImage: PlatformImage? {
        #if canImport(UIKit)
        uiImage
        #else
        nsImage
        #endif
    }
}
