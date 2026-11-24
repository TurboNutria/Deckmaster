import SwiftData
import SwiftUI

/// The home screen: on compact width it is what the app opens on.
struct SidebarView: View {
    @Binding var selection: SidebarItem?

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies
    @State private var isShowingSettings = false

    var body: some View {
        List(selection: $selection) {
            CollectionSidebarSection()
            DecksSidebarSection()
            PlaySidebarSection()
        }
        .navigationTitle(trainerName)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                TrainerAvatarView(avatar: profiles.first?.avatar ?? .none)
                    .frame(width: 32, height: 32)
                    .accessibilityHidden(true)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Settings", systemImage: "gearshape") {
                    isShowingSettings = true
                }
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(viewModel: SettingsViewModel(dependencies: dependencies))
        }
    }

    private var trainerName: String {
        let name = profiles.first?.name ?? ""
        return name.isEmpty ? String(localized: "Trainer") : name
    }
}
