import SwiftUI

/// A card page's colours: the classic background with the card's hue mixed in,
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
        // Card pages keep their own look whatever theme is chosen.
        let page = AppTheme.classic.palette.groupedBackground
        let lightMix = Constants.lightBackgroundMix
        let darkMix = Constants.darkBackgroundMix
        return Color(platformColor: .dynamic { isDark in
            isDark
                ? page.dark.resolved(isDark: true).mixed(with: hueColor, by: darkMix)
                : page.light.resolved(isDark: false).mixed(with: hueColor, by: lightMix)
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
    private static func shaded(_ color: PlatformColor, light: CGFloat, dark: CGFloat) -> Color {
        Color(platformColor: .dynamic { isDark in
            isDark
                ? color.mixed(with: .white, by: dark)
                : color.mixed(with: .black, by: light)
        })
    }
}

nonisolated private extension PlatformColor {
    /// A straight blend in sRGB: 0 keeps this colour, 1 is `other`.
    func mixed(with other: PlatformColor, by fraction: CGFloat) -> PlatformColor {
        let mine = rgba
        let theirs = other.rgba
        let keep = 1 - fraction
        return PlatformColor(
            red: mine.red * keep + theirs.red * fraction,
            green: mine.green * keep + theirs.green * fraction,
            blue: mine.blue * keep + theirs.blue * fraction,
            alpha: mine.alpha * keep + theirs.alpha * fraction
        )
    }
}
