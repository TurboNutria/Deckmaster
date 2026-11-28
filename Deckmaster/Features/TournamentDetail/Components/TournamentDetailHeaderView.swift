import SwiftUI

/// "In progress" or the placing, the name, and the date and venue.
struct TournamentDetailHeaderView: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        static let inProgressSymbol = "clock"
        static let placingSymbol = "trophy.fill"
    }

    let tournament: Tournament

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            status
                .font(.subheadline.weight(.semibold))
            Text(tournament.name)
                .font(.title.bold())
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var status: some View {
        if !tournament.isFinished {
            Label(.tournamentInProgressLabel, systemImage: Constants.inProgressSymbol)
                .foregroundStyle(.tint)
        } else if let placing = tournament.placingText {
            Label(placing, systemImage: Constants.placingSymbol)
                .foregroundStyle(.secondary)
        }
    }

    /// "Saturday, Nov 28 · Card Hub, Madrid".
    private var subtitle: String {
        [tournament.date.formatted(date: .complete, time: .omitted), tournament.venueText]
            .compactMap(\.self)
            .joined(separator: TextSeparator.middleDot)
    }
}
