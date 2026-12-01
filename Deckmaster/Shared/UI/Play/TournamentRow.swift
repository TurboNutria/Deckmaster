import SwiftUI

/// A tournament as a row: its name, date and deck, and the placing or,
/// while it's in progress, the record so far.
struct TournamentRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 32
        static let cornerRadius: CGFloat = 8
        static let symbol = "trophy.fill"
    }

    let tournament: Tournament

    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(.fill.tertiary)
                .frame(width: iconSide, height: iconSide)
                .overlay {
                    Image(systemName: Constants.symbol)
                        .foregroundStyle(.secondary)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(tournament.name)
                Text(tournament.dateAndDeckText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(trailingText)
                .monospaced(showsRecord)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var trailingText: String {
        showsRecord ? tournament.record.recordText : tournament.placingText ?? ""
    }

    /// Records are set in mono, as everywhere; a placing reads as words.
    private var showsRecord: Bool {
        !tournament.isFinished || tournament.placingText == nil
    }
}
