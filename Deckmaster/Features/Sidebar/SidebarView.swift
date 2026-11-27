import SwiftData
import SwiftUI

/// The home screen: on compact width it is what the app opens on.
struct SidebarView: View {
    private enum Constants {
        static let avatarSide: CGFloat = 32
        static let settingsSymbol = "gearshape"
    }

    @Binding var selection: SidebarItem?

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies
    @State private var isShowingSettings = false

    var body: some View {
        List(selection: $selection) {
            Group {
                CollectionSidebarSection()
                    .listSectionSeparator(.visible, edges: .bottom)
                DecksSidebarSection()
                    .listSectionSeparator(.visible, edges: .bottom)
                PlaySidebarSection()
                    .listSectionSeparator(.hidden)
            }
            .listRowSeparator(.hidden)
            .listSectionSeparator(.hidden, edges: .top)
            .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(.themeSidebar)
        .navigationTitle(trainerName)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                TrainerAvatarView(avatar: profiles.first?.avatar ?? .none)
                    .frame(width: Constants.avatarSide, height: Constants.avatarSide)
                    .accessibilityHidden(true)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(.sidebarSettingsButton, systemImage: Constants.settingsSymbol) {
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
        return name.isEmpty ? String(localized: .commonDefaultTrainerNameLabel) : name
    }
}
