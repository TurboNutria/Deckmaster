import PhotosUI
import SwiftUI

/// The avatar with buttons to pick or remove a photo. Reused by Settings › Profile.
struct AvatarPhotoPicker: View {
    let photo: Data?
    let isProcessing: Bool
    let onPick: (Data?) async -> Void

    @State private var item: PhotosPickerItem?

    var body: some View {
        VStack(spacing: 12) {
            TrainerAvatarView(photo: photo)
                .frame(width: 96, height: 96)
                .overlay {
                    if isProcessing { ProgressView() }
                }
                .accessibilityHidden(true)
            HStack(spacing: 20) {
                PhotosPicker(selection: $item, matching: .images) {
                    if photo == nil {
                        Text("Choose a photo")
                    } else {
                        Text("Change photo")
                    }
                }
                if photo != nil {
                    Button("Remove", role: .destructive) {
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
