import SwiftUI

struct ThemeSettingsView: View {
    @AppStorage(AppTheme.storageKey) private var selection: AppTheme = .classic

    var body: some View {
        Form {
            Section {
                ForEach(AppTheme.allCases) { theme in
                    ThemeRow(theme: theme, isSelected: theme == selection) {
                        selection = theme
                    }
                }
            } footer: {
                Text(.themeSettingsFooter)
            }
            .themedRowBackground()
        }
        .themedGroupedList()
        .navigationTitle(.themeSettingsTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ThemeSettingsView()
    }
}
