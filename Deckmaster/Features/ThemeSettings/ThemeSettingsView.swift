import SwiftUI

struct ThemeSettingsView: View {
    var body: some View {
        Form {
            ThemeSettingsSection()
                .themedRowBackground()
        }
        .themedGroupedList()
        .navigationTitle(.themeSettingsTitle)
        .inlineNavigationTitle()
    }
}

#Preview {
    NavigationStack {
        ThemeSettingsView()
    }
}
