import SwiftUI

/// A tournament in the sidebar: its name, date and deck, and the placing or
/// "In progress".
struct TournamentSidebarRow: View {
    private enum Constants {
        static let textSpacing: CGFloat = 2
    }

    let tournament: Tournament

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(tournament.name)
                Text(tournament.dateAndDeckText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Group {
                if !tournament.isFinished {
                    Text(.tournamentInProgressLabel).foregroundStyle(.tint)
                } else if let placing = tournament.placingText {
                    Text(placing).foregroundStyle(.secondary)
                }
            }
            .font(.subheadline)
        }
        .accessibilityElement(children: .combine)
    }
}
