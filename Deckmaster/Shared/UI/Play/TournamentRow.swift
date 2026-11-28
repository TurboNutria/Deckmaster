import SwiftUI

/// A tournament as a row: its name, date and deck, and the placing or,
/// while it's in progress, the record so far.
struct TournamentRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 32
        static let cornerRadius: CGFloat = 8
        static let symbol = "trophy.fill"
        static let backgroundOpacity = 0.15
    }

    let tournament: Tournament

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
                Text(tournament.name)
                Text(tournament.dateAndDeckText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(trailingText)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var trailingText: String {
        if tournament.isFinished, let placing = tournament.placingText { return placing }
        return tournament.record.recordText
    }
}
