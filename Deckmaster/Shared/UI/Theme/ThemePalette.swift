import SwiftUI

/// One theme's colours, each in a light and a dark version.
nonisolated struct ThemePalette {
    nonisolated struct Pair {
        let light: PlatformColor
        let dark: PlatformColor

        init(light: PlatformColor, dark: PlatformColor) {
            self.light = light
            self.dark = dark
        }

        init(light: UInt32, dark: UInt32) {
            self.init(light: PlatformColor(hex: light), dark: PlatformColor(hex: dark))
        }

        func color(for scheme: ColorScheme) -> PlatformColor {
            scheme == .dark ? dark : light
        }
    }

    /// Behind the sidebar list.
    let sidebar: Pair
    /// Behind plain screens such as grids.
    let background: Pair
    /// Behind grouped lists, forms and tiled pages.
    let groupedBackground: Pair
    /// Rows of grouped lists, and tiles.
    let surface: Pair
    /// The main colour: buttons, links, toggles and the toolbar.
    let accent: Pair
    /// Text and symbols on a fill of the main colour, such as a prominent button.
    let onAccent: Pair
    /// What's chosen or under way: checkmarks, selected chips, "In progress".
    let highlight: Pair
    /// Text and symbols.
    let text: Pair
}

nonisolated extension AppTheme {
    var palette: ThemePalette {
        switch self {
        case .classic: .classic
        case .pastelPink: .pastelPink
        case .pastelBlue: .pastelBlue
        case .pokedex: .pokedex
        case .red: .red
        case .green: .green
        case .blue: .blue
        }
    }
}

/// Light versions keep accents at 3:1 or more on their surfaces, and text at 4.5:1.
nonisolated private extension ThemePalette {
    /// Light mode keeps the system colours; dark mode swaps pure black for a blue-grey slate.
    static var classic: ThemePalette {
        let accent = Pair(light: 0x0062CC, dark: 0x4D9DFF)
        return ThemePalette(
            sidebar: Pair(light: .platformBackground, dark: PlatformColor(hex: 0x232930)),
            background: Pair(light: .platformBackground, dark: PlatformColor(hex: 0x1D2129)),
            groupedBackground: Pair(light: .platformGroupedBackground, dark: PlatformColor(hex: 0x1D2129)),
            surface: Pair(light: .platformGroupedSurface, dark: PlatformColor(hex: 0x2C313A)),
            accent: accent,
            onAccent: Pair(light: .white, dark: .white),
            highlight: accent,
            text: Pair(light: .platformLabel, dark: .platformLabel)
        )
    }

    static var pastelPink: ThemePalette {
        ThemePalette(
            sidebar: Pair(light: 0xFDEEF3, dark: 0x2B1F25),
            background: Pair(light: 0xFFF7FA, dark: 0x241A1F),
            groupedBackground: Pair(light: 0xFCEFF4, dark: 0x241A1F),
            surface: Pair(light: 0xFFFFFF, dark: 0x37282F),
            accent: Pair(light: 0xC2407A, dark: 0xF5A3C4),
            onAccent: Pair(light: 0xFFFFFF, dark: 0x3A1726),
            highlight: Pair(light: 0x9B6FD0, dark: 0xC9B0F2),
            text: Pair(light: 0x4A2333, dark: 0xFBE9F0)
        )
    }

    static var pastelBlue: ThemePalette {
        ThemePalette(
            sidebar: Pair(light: 0xECF4FC, dark: 0x1E2632),
            background: Pair(light: 0xF5F9FE, dark: 0x19202B),
            groupedBackground: Pair(light: 0xEBF2FA, dark: 0x19202B),
            surface: Pair(light: 0xFFFFFF, dark: 0x27313F),
            accent: Pair(light: 0x2F6FB5, dark: 0x9CC8F0),
            onAccent: Pair(light: 0xFFFFFF, dark: 0x14283D),
            highlight: Pair(light: 0x2E9C8F, dark: 0xA8E3D6),
            text: Pair(light: 0x1F3347, dark: 0xE8F1FA)
        )
    }

    /// The first-generation device: red shell, white screen, blue lens.
    static var pokedex: ThemePalette {
        ThemePalette(
            sidebar: Pair(light: 0xFCE4E7, dark: 0x3A1419),
            background: Pair(light: 0xFAFAFA, dark: 0x1C1718),
            groupedBackground: Pair(light: 0xF1F1F3, dark: 0x1C1718),
            surface: Pair(light: 0xFFFFFF, dark: 0x2C2426),
            accent: Pair(light: 0xDC0A2D, dark: 0xFF5A6E),
            onAccent: Pair(light: 0xFFFFFF, dark: 0xFFFFFF),
            highlight: Pair(light: 0x2A75BB, dark: 0x6CB4FF),
            text: Pair(light: 0x1A1A1A, dark: 0xF5F5F5)
        )
    }

    static var red: ThemePalette {
        ThemePalette(
            sidebar: Pair(light: 0xFCE9E4, dark: 0x2E1916),
            background: Pair(light: 0xFFF6F3, dark: 0x251614),
            groupedBackground: Pair(light: 0xFAECE8, dark: 0x251614),
            surface: Pair(light: 0xFFFFFF, dark: 0x382320),
            accent: Pair(light: 0xC62D1F, dark: 0xFF6B5B),
            onAccent: Pair(light: 0xFFFFFF, dark: 0xFFFFFF),
            highlight: Pair(light: 0xD9631E, dark: 0xFFA654),
            text: Pair(light: 0x3B1410, dark: 0xFBEDEA)
        )
    }

    /// Leans on the original handheld's four greens.
    static var green: ThemePalette {
        ThemePalette(
            sidebar: Pair(light: 0xE3EDC8, dark: 0x172917),
            background: Pair(light: 0xF1F6E4, dark: 0x112011),
            groupedBackground: Pair(light: 0xE9F0D6, dark: 0x112011),
            surface: Pair(light: 0xF9FCF0, dark: 0x1E321E),
            accent: Pair(light: 0x306230, dark: 0x9BBC0F),
            onAccent: Pair(light: 0xFFFFFF, dark: 0x0F380F),
            highlight: Pair(light: 0x5C7F12, dark: 0xC4E06A),
            text: Pair(light: 0x0F380F, dark: 0xE3F0C8)
        )
    }

    static var blue: ThemePalette {
        ThemePalette(
            sidebar: Pair(light: 0xE4ECF9, dark: 0x18223A),
            background: Pair(light: 0xF2F6FC, dark: 0x131B2C),
            groupedBackground: Pair(light: 0xE7EDF7, dark: 0x131B2C),
            surface: Pair(light: 0xFFFFFF, dark: 0x1F2A42),
            accent: Pair(light: 0x1D4FA8, dark: 0x6E9BFF),
            onAccent: Pair(light: 0xFFFFFF, dark: 0xFFFFFF),
            highlight: Pair(light: 0x1F8FC4, dark: 0x5CC8F0),
            text: Pair(light: 0x0F1E3A, dark: 0xE6EDFA)
        )
    }
}
