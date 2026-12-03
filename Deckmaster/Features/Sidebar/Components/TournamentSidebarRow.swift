import SwiftUI

/// A tournament in the sidebar: the deck played as its icon, its name, date
/// and deck, and the placing or "In progress".
struct TournamentSidebarRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 24
        static let textSpacing: CGFloat = 2
    }

    let tournament: Tournament

    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide

    var body: some View {
        // A Label, so the name lines up with "All matches" above it.
        Label {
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
                        Text(.tournamentInProgressLabel).foregroundStyle(.themeHighlight)
                    } else if let placing = tournament.placingText {
                        Text(placing).foregroundStyle(.secondary)
                    }
                }
                .font(.subheadline)
            }
        } icon: {
            DeckAvatarView(cardID: tournament.version?.deck?.heroCardID)
                .frame(width: avatarSide, height: avatarSide)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
