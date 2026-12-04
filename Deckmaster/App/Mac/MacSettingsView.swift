#if os(macOS)
import SwiftUI

/// The Settings window (⌘,): what the iPhone's settings sheet holds, in tabs.
struct MacSettingsView: View {
    private enum Constants {
        static let width: CGFloat = 560
        static let height: CGFloat = 600
        static let generalSymbol = "gearshape"
        static let playSymbol = "trophy"
        static let dataSymbol = "externaldrive"
        static let aboutSymbol = "info.circle"
    }

    @State private var viewModel: SettingsViewModel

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
                MacPlaySettingsTab()
            } label: {
                Label(.settingsPlayHeader, systemImage: Constants.playSymbol)
            }
            Tab {
                MacDataSettingsTab(viewModel: viewModel)
            } label: {
                Label(.settingsDataHeader, systemImage: Constants.dataSymbol)
            }
            Tab {
                Form {
                    SettingsAboutSection()
                        .themedRowBackground()
                }
                .themedGroupedList()
            } label: {
                Label(.settingsAboutHeader, systemImage: Constants.aboutSymbol)
            }
        }
        .frame(width: Constants.width, height: Constants.height)
    }
}
#endif
