import Foundation

/// TCGdex image URLs come without quality or extension.
nonisolated enum TCGdexAssets {
    enum Quality: String {
        case low, high
    }

    static func cardImage(_ base: URL, quality: Quality = .high) -> URL {
        base.appending(path: "\(quality.rawValue).webp")
    }

    /// Set logos and symbols.
    static func setImage(_ base: URL) -> URL {
        base.appendingPathExtension("webp")
    }
}
