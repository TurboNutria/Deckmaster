import SwiftUI

struct ProfileView: View {
    private enum Constants {
        static let useCardSymbol = "rectangle.portrait"
    }

    @State private var viewModel: ProfileViewModel
    @FocusState private var isNameFocused: Bool

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            Group {
                Section {
                    AvatarPhotoPicker(avatar: viewModel.avatar, isProcessing: viewModel.isProcessingPhoto) { data in
                        await viewModel.setPhoto(data)
                    }
                    NavigationLink {
                        AvatarCardPickerView(selectedCardID: viewModel.avatar.cardID) { id in
                            viewModel.chooseCard(id: id)
                        }
                    } label: {
                        Label(.profileUseCardLink, systemImage: Constants.useCardSymbol)
                    }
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
                }
            }
            .listRowBackground(Color.themeSurface)
        }
        .themedGroupedList()
        .navigationTitle(.profileRootTitle)
        .onChange(of: isNameFocused) { _, focused in
            if !focused { viewModel.commitName() }
        }
        .onDisappear { viewModel.commitName() }
    }
}
