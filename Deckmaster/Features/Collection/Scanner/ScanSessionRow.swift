import SwiftUI

struct ScanSessionRow: View {
    let entry: ScannerViewModel.SessionEntry
    let onUndo: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.card.name)
                Text(entry.variant.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("+\(entry.count)")
                .monospacedDigit()
                .foregroundStyle(.secondary)
            Button("Undo", action: onUndo)
                .buttonStyle(.borderless)
        }
        .swipeActions {
            Button("Undo", role: .destructive, action: onUndo)
        }
    }
}
