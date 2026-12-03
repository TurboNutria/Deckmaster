// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

struct ScanSessionRow: View {
    private enum Constants {
        static let titleSpacing: CGFloat = 2
    }

    let entry: ScannerViewModel.SessionEntry
    let onUndo: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.titleSpacing) {
                Text(entry.card.name)
                Text(entry.variant.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(.scannerAddedCountLabel(entry.count))
                .monospacedDigit()
                .foregroundStyle(.secondary)
            Button(.scannerUndoButton, action: onUndo)
                .buttonStyle(.borderless)
        }
        .swipeActions {
            Button(.scannerUndoButton, role: .destructive, action: onUndo)
        }
    }
}
#endif
