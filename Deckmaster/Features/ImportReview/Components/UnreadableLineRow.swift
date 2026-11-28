import SwiftUI

/// A pasted line that is neither a card nor a header, shown as written.
struct UnreadableLineRow: View {
    private enum Constants {
        static let symbol = "text.badge.xmark"
        static let textSpacing: CGFloat = 2
    }

    let line: DecodedDeckList.UnreadableLine

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.textSpacing) {
            Label(.importReviewUnreadableLabel(line.lineNumber), systemImage: Constants.symbol)
                .foregroundStyle(.red)
            Text(verbatim: line.text)
                .font(.footnote.monospaced())
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
