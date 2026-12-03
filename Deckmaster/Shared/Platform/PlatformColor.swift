import SwiftUI
#if canImport(UIKit)
import UIKit

typealias PlatformColor = UIColor
#else
import AppKit

typealias PlatformColor = NSColor
#endif

nonisolated extension PlatformColor {
    /// A colour that picks its value from light or dark mode where it's drawn.
    static func dynamic(_ provider: @escaping @Sendable (_ isDark: Bool) -> PlatformColor) -> PlatformColor {
        #if canImport(UIKit)
        UIColor { traits in provider(traits.userInterfaceStyle == .dark) }
        #else
        NSColor(name: nil) { appearance in
            provider(appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua)
        }
        #endif
    }

    /// This colour as it's drawn in light or dark mode, in sRGB.
    func resolved(isDark: Bool) -> PlatformColor {
        #if canImport(UIKit)
        resolvedColor(with: UITraitCollection(userInterfaceStyle: isDark ? .dark : .light))
        #else
        let appearance = NSAppearance(named: isDark ? .darkAqua : .aqua) ?? .currentDrawing()
        var resolved = self
        appearance.performAsCurrentDrawingAppearance {
            resolved = self.usingColorSpace(.sRGB) ?? self
        }
        return resolved
        #endif
    }

    /// Red, green, blue and alpha in sRGB.
    var rgba: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        var (red, green, blue, alpha): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        #if canImport(UIKit)
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #else
        (usingColorSpace(.sRGB) ?? self).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #endif
        return (red, green, blue, alpha)
    }

    /// Behind plain screens.
    static var platformBackground: PlatformColor {
        #if canImport(UIKit)
        .systemBackground
        #else
        .windowBackgroundColor
        #endif
    }

    /// Behind grouped lists and forms.
    static var platformGroupedBackground: PlatformColor {
        #if canImport(UIKit)
        .systemGroupedBackground
        #else
        .windowBackgroundColor
        #endif
    }

    /// Rows of grouped lists.
    static var platformGroupedSurface: PlatformColor {
        #if canImport(UIKit)
        .secondarySystemGroupedBackground
        #else
        .controlBackgroundColor
        #endif
    }

    static var platformLabel: PlatformColor {
        #if canImport(UIKit)
        .label
        #else
        .labelColor
        #endif
    }
}

nonisolated extension Color {
    init(platformColor: PlatformColor) {
        #if canImport(UIKit)
        self.init(uiColor: platformColor)
        #else
        self.init(nsColor: platformColor)
        #endif
    }
}
