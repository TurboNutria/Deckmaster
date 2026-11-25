import SwiftData
import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel
    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        let profile = profiles.first
        NavigationStack {
            Form {
                Section {
                    NavigationLink {
                        ProfileSettingsView(viewModel: ProfileSettingsViewModel(
                            profiles: dependencies.profiles,
                            name: profile?.name ?? "",
                            avatar: profile?.avatar ?? .none
                        ))
                    } label: {
                        ProfileSettingsRow(name: profile?.name ?? "", avatar: profile?.avatar ?? .none)
                    }
                }
                Section {
                    CatalogRefreshRow(state: viewModel.catalog.state, lastUpdated: viewModel.catalog.lastUpdated) {
                        viewModel.updateCatalog()
                    }
                    ImageCacheRow(size: viewModel.imageCacheSize) {
                        Task { await viewModel.clearImageCache() }
                    }
                } header: {
                    Text("Catalog")
                } footer: {
                    Text("Card data is checked for new sets once a week.")
                }
                SettingsAboutSection()
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task { await viewModel.measureImageCache() }
        }
    }
}

#Preview(traits: .sampleData) {
    SettingsView(viewModel: SettingsViewModel(dependencies: .inMemory))
}
