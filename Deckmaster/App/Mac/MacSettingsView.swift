#if os(macOS)
import SwiftUI

/// The Settings window (⌘,): what the iPhone's settings sheet holds, in tabs.
struct MacSettingsView: View {
    private enum Constants {
        static let width: CGFloat = 560
        static let height: CGFloat = 520
        static let generalSymbol = "gearshape"
        static let playSymbol = "trophy"
        static let dataSymbol = "externaldrive"
        static let aboutSymbol = "info.circle"
    }

    @State private var viewModel: SettingsViewModel
    @Environment(\.dependencies) private var dependencies

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        TabView {
            Tab {
                MacGeneralSettingsTab()
            } label: {
                Label(.settingsGeneralTab, systemImage: Constants.generalSymbol)
            }
            Tab {
                NavigationStack {
                    ArchetypesSettingsView(viewModel: ArchetypesSettingsViewModel(dependencies: dependencies))
                }
            } label: {
                Label(.settingsPlayHeader, systemImage: Constants.playSymbol)
            }
            Tab {
                MacDataSettingsTab(viewModel: viewModel)
            } label: {
                Label(.settingsDataHeader, systemImage: Constants.dataSymbol)
            }
            Tab {
                Form { SettingsAboutSection() }
                    .formStyle(.grouped)
            } label: {
                Label(.settingsAboutHeader, systemImage: Constants.aboutSymbol)
            }
        }
        .frame(width: Constants.width, height: Constants.height)
    }
}
#endif
