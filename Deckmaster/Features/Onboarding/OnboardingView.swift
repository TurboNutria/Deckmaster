import SwiftData
import SwiftUI

/// Cannot be swiped away: it closes once the profile is saved.
struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    @Environment(\.dismiss) private var dismiss
    /// Watched so a profile iCloud brings while the sheet is open fills the form.
    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]

    init(viewModel: OnboardingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        AvatarPhotoPicker(avatar: viewModel.avatar, isProcessing: viewModel.isProcessingPhoto) { data in
                            await viewModel.setPhoto(data)
                        }
                    }
                    Section {
                        TextField(.onboardingTrainerNamePlaceholder, text: $viewModel.name)
                            .textContentType(.nickname)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                    } header: {
                        Text(.onboardingTrainerNameHeader)
                    } footer: {
                        OnboardingNameFooter(
                            saveError: viewModel.saveError,
                            isCheckingICloud: viewModel.isCheckingICloud,
                            isShowingSavedProfile: viewModel.isShowingSavedProfile
                        )
                    }
                    Section {
                        CatalogDownloadStatusView(state: viewModel.downloadState) {
                            viewModel.startDownload()
                        }
                    } header: {
                        Text(.onboardingCardIndexHeader)
                    } footer: {
                        Text(.onboardingCardIndexFooter)
                    }
                }
                .listRowBackground(Color.themeSurface)
            }
            .themedGroupedList()
            .navigationTitle(.onboardingRootTitle)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.onboardingStartButton) {
                        if viewModel.finish() { dismiss() }
                    }
                    .disabled(!viewModel.canStart)
                }
            }
        }
        .interactiveDismissDisabled()
        .onChange(of: profiles.first?.persistentModelID, initial: true) {
            if let profile = profiles.first {
                viewModel.showSavedProfile(name: profile.name, avatar: profile.avatar)
            }
        }
        .onAppear { viewModel.startDownload() }
        .onDisappear { viewModel.stopDownload() }
    }
}
