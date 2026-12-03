import SwiftData
import SwiftUI

/// The home screen: on compact width it is what the app opens on.
struct SidebarView: View {
    private enum Constants {
        static let avatarSide: CGFloat = 32
        static let settingsSymbol = "gearshape"
        #if os(macOS)
        /// Keeps rows, headers and the selection off the sidebar's edges.
        static let horizontalMargin: CGFloat = 12
        static let minWidth: CGFloat = 240
        static let idealWidth: CGFloat = 280
        static let maxWidth: CGFloat = 360
        #endif
    }

    @Binding var selection: SidebarItem?

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    #if os(iOS)
    @Environment(\.dependencies) private var dependencies
    @State private var isShowingSettings = false
    #endif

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
        #if os(macOS)
        .padding(.horizontal, Constants.horizontalMargin)
        .navigationSplitViewColumnWidth(min: Constants.minWidth, ideal: Constants.idealWidth, max: Constants.maxWidth)
        #endif
        .scrollContentBackground(.hidden)
        .background(.themeSidebar)
        .navigationTitle(trainerName)
        #if os(iOS)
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
        #else
        .safeAreaInset(edge: .bottom) {
            SidebarProfileFooter(name: trainerName, avatar: profiles.first?.avatar ?? .none)
        }
        #endif
    }

    private var trainerName: String {
        let name = profiles.first?.name ?? ""
        return name.isEmpty ? String(localized: .commonDefaultTrainerNameLabel) : name
    }
}
