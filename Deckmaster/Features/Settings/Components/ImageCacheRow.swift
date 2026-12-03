import SwiftUI

struct ImageCacheRow: View {
    private enum Constants {
        static let spacing: CGFloat = 4
        static let symbol = "photo.stack"
        static let emptySize = 0
    }

    let size: Int?
    let onClear: () -> Void

    @State private var isConfirming = false

    var body: some View {
        LabeledContent {
            Button(.settingsClearImagesButton, role: .destructive) {
                isConfirming = true
            }
            .buttonStyle(.borderless)
            .disabled(size == Constants.emptySize)
        } label: {
            Label {
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    Text(.settingsCardImagesLabel)
                    if let size {
                        Text(Int64(size), format: .byteCount(style: .file))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            } icon: {
                Image(systemName: Constants.symbol)
            }
        }
        .confirmationDialog(.settingsClearImagesTitle, isPresented: $isConfirming, titleVisibility: .visible) {
            Button(.settingsClearImagesConfirmButton, role: .destructive, action: onClear)
        } message: {
            Text(.settingsClearImagesMessage)
        }
    }
}
