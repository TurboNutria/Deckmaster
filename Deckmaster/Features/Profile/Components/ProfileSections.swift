import SwiftUI

/// The avatar and the trainer's name, saved as they change. Its own page on
/// iOS, the top of General in the Mac's Settings.
struct ProfileSections: View {
    private enum Constants {
        static let useCardSymbol = "rectangle.portrait"
    }

    @State private var viewModel: ProfileViewModel
    @State private var isChoosingCard = false
    @FocusState private var isNameFocused: Bool

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Section {
            AvatarPhotoPicker(avatar: viewModel.avatar, isProcessing: viewModel.isProcessingPhoto) { data in
                await viewModel.setPhoto(data)
            }
            useCardButton
        } footer: {
            if let saveError = viewModel.saveError {
                Text(saveError).foregroundStyle(.red)
            }
        }
        Section(.profileTrainerNameHeader) {
            TextField(.profileTrainerNamePlaceholder, text: $viewModel.name)
                .textContentType(.nickname)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isNameFocused)
                .onSubmit { viewModel.commitName() }
                .onChange(of: isNameFocused) { _, focused in
                    if !focused { viewModel.commitName() }
                }
                .onDisappear { viewModel.commitName() }
        }
    }

    /// Pushes on iOS. The Mac's Settings window has no stack to push on, so it's a sheet there.
    @ViewBuilder private var useCardButton: some View {
        #if os(macOS)
        Button(.profileUseCardLink, systemImage: Constants.useCardSymbol) { isChoosingCard = true }
            .sheet(isPresented: $isChoosingCard) {
                NavigationStack {
                    cardPicker
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(.commonCancelButton) { isChoosingCard = false }
                            }
                        }
                }
                .sheetFrame()
            }
        #else
        NavigationLink {
            cardPicker
        } label: {
            Label(.profileUseCardLink, systemImage: Constants.useCardSymbol)
        }
        #endif
    }

    private var cardPicker: some View {
        AvatarCardPickerView(selectedCardID: viewModel.avatar.cardID) { id in
            viewModel.chooseCard(id: id)
        }
    }
}
