#if os(macOS)
import SwiftUI

/// The menu bar's quick log, then the archetypes.
struct MacPlaySettingsTab: View {
    @AppStorage(QuickLogPreferences.isShownKey) private var showsQuickLog = true
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        ArchetypesSettingsView(viewModel: ArchetypesSettingsViewModel(dependencies: dependencies)) {
            Section {
                Toggle(.settingsShowInMenuBarToggle, isOn: $showsQuickLog)
            } footer: {
                Text(.settingsShowInMenuBarFooter)
            }
        }
    }
}
#endif
