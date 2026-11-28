import SwiftUI
import UIKit

/// A card page's colours: the app's background with the card's hue mixed in,
/// and text and tint in a shade of it that stays readable.
nonisolated struct CardTheme {
    private enum Constants {
        /// Light surfaces need more of the hue to read as strongly as dark ones.
        static let lightBackgroundMix: CGFloat = 0.24
        static let darkBackgroundMix: CGFloat = 0.12
        /// How far the hue moves towards black (light) or white (dark) for
        /// secondary text, keeping it above 4.5:1 on the tinted background.
        static let lightTextShade: CGFloat = 0.5
        static let darkTextShade: CGFloat = 0.5
        static let lightAccentShade: CGFloat = 0.25
        static let darkAccentShade: CGFloat = 0.15
    }

    let hue: CardHue

    /// Behind the page.
    @MainActor var background: Color {
        let hueColor = hue.color
        let dark = Palette.background
        let lightMix = Constants.lightBackgroundMix
        let darkMix = Constants.darkBackgroundMix
        return Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? dark.mixed(with: hueColor, by: darkMix)
                : UIColor.systemGroupedBackground.resolvedColor(with: traits).mixed(with: hueColor, by: lightMix)
        })
    }

    /// Secondary text and section headers.
    var secondaryText: Color {
        Self.shaded(hue.color, light: Constants.lightTextShade, dark: Constants.darkTextShade)
    }

    /// Controls and the toolbar.
    var accent: Color {
        Self.shaded(hue.color, light: Constants.lightAccentShade, dark: Constants.darkAccentShade)
    }

    /// Towards black in light mode and towards white in dark mode.
    private static func shaded(_ color: UIColor, light: CGFloat, dark: CGFloat) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? color.mixed(with: .white, by: dark)
                : color.mixed(with: .black, by: light)
        })
    }
}

nonisolated private extension CardHue {
    /// Close to the colours printed on the cards, softened to sit beside the slate theme.
    var color: UIColor {
        switch self {
        case .grass: UIColor(hex: 0x5FA343)
        case .fire: UIColor(hex: 0xE4572E)
        case .water: UIColor(hex: 0x2F8FD8)
        case .lightning: UIColor(hex: 0xE8B923)
        case .psychic: UIColor(hex: 0x9B5BB5)
        case .fighting: UIColor(hex: 0xB5651D)
        case .darkness: UIColor(hex: 0x2F4F5A)
        case .metal: UIColor(hex: 0x8A9AA6)
        case .dragon: UIColor(hex: 0xB8952B)
        case .fairy: UIColor(hex: 0xE07AA8)
        case .colorless: UIColor(hex: 0xB8B4A8)
        case .item: UIColor(hex: 0x3C7DC4)
        case .supporter: UIColor(hex: 0xE0812F)
        case .stadium: UIColor(hex: 0x4E9E5C)
        case .tool: UIColor(hex: 0x8A5BB5)
        }
    }
}

nonisolated private extension UIColor {
    /// A straight blend in sRGB: 0 keeps this colour, 1 is `other`.
    func mixed(with other: UIColor, by fraction: CGFloat) -> UIColor {
        var (r1, g1, b1, a1): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        var (r2, g2, b2, a2): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        other.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        let keep = 1 - fraction
        return UIColor(
            red: r1 * keep + r2 * fraction,
            green: g1 * keep + g2 * fraction,
            blue: b1 * keep + b2 * fraction,
            alpha: a1 * keep + a2 * fraction
        )
    }
}
