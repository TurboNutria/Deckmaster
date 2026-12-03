#if os(macOS)
import SwiftUI

/// The card catalog, the image cache and backups.
struct MacDataSettingsTab: View {
    private enum Constants {
        static let backupSymbol = "externaldrive"
    }

    let viewModel: SettingsViewModel

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    CatalogRefreshRow(state: viewModel.catalogState, lastUpdated: viewModel.catalogLastUpdated) {
                        viewModel.updateCatalog()
                    }
                    ImageCacheRow(size: viewModel.imageCacheSize) {
                        Task { await viewModel.clearImages() }
                    }
                } header: {
                    Text(.settingsCatalogHeader)
                } footer: {
                    Text(.settingsCatalogFooter)
                }
                Section {
                    NavigationLink {
                        BackupSettingsView(viewModel: BackupSettingsViewModel(dependencies: dependencies))
                    } label: {
                        Label(.backupTitle, systemImage: Constants.backupSymbol)
                    }
                }
            }
            .formStyle(.grouped)
            .task { await viewModel.measureImages() }
        }
    }
}
#endif
