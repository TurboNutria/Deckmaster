#if os(macOS)
import SwiftUI

/// The menu bar's quick log, and the archetypes.
struct MacPlaySettingsTab: View {
    private enum Constants {
        static let archetypesSymbol = "square.stack.3d.up"
    }

    @AppStorage(QuickLogPreferences.isShownKey) private var showsQuickLog = true
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(.settingsShowInMenuBarToggle, isOn: $showsQuickLog)
                } footer: {
                    Text(.settingsShowInMenuBarFooter)
                }
                Section {
                    NavigationLink {
                        ArchetypesSettingsView(viewModel: ArchetypesSettingsViewModel(dependencies: dependencies))
                    } label: {
                        Label(.settingsArchetypesLabel, systemImage: Constants.archetypesSymbol)
                    }
                }
            }
            .formStyle(.grouped)
        }
    }
}
#endif
