import PhotosUI
import SwiftUI

/// The avatar with buttons to pick a photo or remove the avatar. Reused by Settings › Profile.
struct AvatarPhotoPicker: View {
    private enum Constants {
        static let avatarSide: CGFloat = 96
        static let spacing: CGFloat = 12
        static let buttonSpacing: CGFloat = 20
    }

    let avatar: TrainerAvatar
    let isProcessing: Bool
    var avatarSide: CGFloat = Constants.avatarSide
    let onPick: (Data?) async -> Void

    @State private var item: PhotosPickerItem?

    var body: some View {
        VStack(spacing: Constants.spacing) {
            TrainerAvatarView(avatar: avatar)
                .frame(width: avatarSide, height: avatarSide)
                .overlay {
                    if isProcessing { ProgressView() }
                }
                .accessibilityHidden(true)
            HStack(spacing: Constants.buttonSpacing) {
                PhotosPicker(selection: $item, matching: .images) {
                    if avatar.photo == nil {
                        Text(.avatarPickerChoosePhotoButton)
                    } else {
                        Text(.avatarPickerChangePhotoButton)
                    }
                }
                if avatar != .none {
                    Button(.avatarPickerRemoveButton, role: .destructive) {
                        item = nil
                        Task { await onPick(nil) }
                    }
                }
            }
            // Several buttons in one Form row would all fire on a tap.
            .buttonStyle(.borderless)
        }
        .frame(maxWidth: .infinity)
        .task(id: item) {
            guard let item else { return }
            let data = try? await item.loadTransferable(type: Data.self)
            await onPick(data)
        }
    }
}
