import SwiftUI

/// A testing session as a row: its name, a detail line and the record so far.
struct TestingSessionRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 32
        static let cornerRadius: CGFloat = 8
        static let symbol = "testtube.2"
        static let backgroundOpacity = 0.15
    }

    let session: TestingSession
    /// Play shows the date and deck; the deck's stats, the record by version.
    var detail: String?

    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(.tint.opacity(Constants.backgroundOpacity))
                .frame(width: iconSide, height: iconSide)
                .overlay {
                    Image(systemName: Constants.symbol)
                        .foregroundStyle(.tint)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(session.name)
                Text(detail ?? session.dateAndDeckText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Spacer()
            Text(session.record.recordText)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
