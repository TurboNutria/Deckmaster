import SwiftUI

/// Every theme to pick from. Its own page on iOS, part of General in the Mac's Settings.
struct ThemeSettingsSection: View {
    var header: LocalizedStringResource?

    @AppStorage(AppTheme.storageKey) private var selection: AppTheme = .classic

    var body: some View {
        Section {
            ForEach(AppTheme.allCases) { theme in
                ThemeRow(theme: theme, isSelected: theme == selection) {
                    selection = theme
                }
            }
        } header: {
            if let header {
                Text(header)
            }
        } footer: {
            Text(.themeSettingsFooter)
        }
    }
}
