import SwiftUI

/// The app's colour themes, chosen in Settings and kept on this device.
/// Raw values are saved in user defaults: don't rename them.
nonisolated enum AppTheme: String, CaseIterable, Identifiable {
    case classic
    case pastelPink
    case pastelBlue
    case pokedex
    case red
    case green
    case blue

    static let storageKey = "appTheme"

    var id: Self { self }
}

nonisolated extension EnvironmentValues {
    @Entry var appTheme: AppTheme = .classic
}

extension View {
    /// Paints the views inside with a theme: its main colour as the tint, its
    /// text colour as the foreground, and its surfaces through `.theme…` styles.
    func appTheme(_ theme: AppTheme) -> some View {
        tint(ThemeColor.themeAccent)
            .foregroundStyle(.themeText)
            .environment(\.appTheme, theme)
    }
}
