import SwiftUI

/// Cannot be swiped away: it closes once the profile is saved.
struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    @Environment(\.dismiss) private var dismiss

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
                        if let saveError = viewModel.saveError {
                            Text(saveError).foregroundStyle(.red)
                        }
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
        .onAppear { viewModel.startDownload() }
        .onDisappear { viewModel.stopDownload() }
    }
}
