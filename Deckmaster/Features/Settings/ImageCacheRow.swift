import SwiftUI

struct ImageCacheRow: View {
    let size: Int?
    let onClear: () -> Void

    @State private var isConfirming = false

    var body: some View {
        LabeledContent {
            Button("Clear", role: .destructive) {
                isConfirming = true
            }
            .buttonStyle(.borderless)
            .disabled(size == 0)
        } label: {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Card images")
                    if let size {
                        Text(Int64(size), format: .byteCount(style: .file))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            } icon: {
                Image(systemName: "photo.stack")
            }
        }
        .confirmationDialog("Clear card images?", isPresented: $isConfirming, titleVisibility: .visible) {
            Button("Clear card images", role: .destructive, action: onClear)
        } message: {
            Text("They download again when you open a set. Your collection isn’t affected.")
        }
    }
}
