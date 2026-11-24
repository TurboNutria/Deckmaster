import SwiftUI

struct ProfileSettingsView: View {
    @State private var viewModel: ProfileSettingsViewModel
    @FocusState private var isNameFocused: Bool

    init(viewModel: ProfileSettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            Section {
                AvatarPhotoPicker(avatar: viewModel.avatar, isProcessing: viewModel.isProcessingPhoto) { data in
                    await viewModel.setPhoto(data)
                }
                NavigationLink {
                    AvatarCardPickerView(selectedCardID: viewModel.avatar.cardID) { id in
                        viewModel.chooseCard(id: id)
                    }
                } label: {
                    Label("Use a card from your collection", systemImage: "rectangle.portrait")
                }
            } footer: {
                if let saveError = viewModel.saveError {
                    Text(saveError).foregroundStyle(.red)
                }
            }
            Section("Trainer name") {
                TextField("Trainer name", text: $viewModel.name)
                    .textContentType(.nickname)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($isNameFocused)
                    .onSubmit { viewModel.commitName() }
            }
        }
        .navigationTitle("Profile")
        .onChange(of: isNameFocused) { _, focused in
            if !focused { viewModel.commitName() }
        }
        .onDisappear { viewModel.commitName() }
    }
}
