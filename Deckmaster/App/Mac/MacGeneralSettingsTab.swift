#if os(macOS)
import SwiftData
import SwiftUI

/// The trainer's profile and the app's colours.
struct MacGeneralSettingsTab: View {
    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        let profile = profiles.first
        NavigationStack {
            Form {
                Section {
                    NavigationLink {
                        ProfileView(viewModel: ProfileViewModel(
                            dependencies: dependencies,
                            name: profile?.name ?? "",
                            avatar: profile?.avatar ?? .none
                        ))
                    } label: {
                        ProfileSettingsRow(name: profile?.name ?? "", avatar: profile?.avatar ?? .none)
                    }
                }
                Section(.settingsAppearanceHeader) {
                    ThemeSettingsRow()
                }
            }
            .formStyle(.grouped)
        }
    }
}
#endif
