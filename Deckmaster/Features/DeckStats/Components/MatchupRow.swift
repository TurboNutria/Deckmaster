import SwiftUI

/// An opponent archetype with the deck's record against it, and its win rate
/// once there are enough matches to mean something.
struct MatchupRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 28
        static let unknownSymbol = "questionmark.circle"
    }

    let matchup: DeckStats.Matchup

    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide

    var body: some View {
        HStack {
            Group {
                if let name = matchup.name {
                    ArchetypeIconView(name: name)
                } else {
                    Image(systemName: Constants.unknownSymbol)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: iconSide, height: iconSide)
            .accessibilityHidden(true)
            if let name = matchup.name {
                Text(name)
            } else {
                Text(.deckStatsUnknownOpponentLabel).foregroundStyle(.secondary)
            }
            Spacer()
            if matchup.showsWinRate, let winRate = matchup.record.winRate {
                Text(winRate, format: .wholePercent)
                    .foregroundStyle(.secondary)
            }
            Text(matchup.record.recordText)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}
