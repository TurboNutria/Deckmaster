import SwiftUI

/// The deck's record, win rate and last results, opening its stats. With no
/// matches yet it offers to log one.
struct DeckRecordSection: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let badgeSide: CGFloat = 22
        static let badgeSpacing: CGFloat = 4
        static let chevronSymbol = "chevron.right"
        static let logMatchSymbol = "plus.circle"
    }

    let deck: Deck
    let titleStyle: Color
    let onLogMatch: () -> Void

    @ScaledMetric(relativeTo: .body) private var badgeSide = Constants.badgeSide

    var body: some View {
        let stats = DeckStatsCalculator.stats(for: deck.matches.map(\.summary))
        GlassSection(title: Text(.deckDetailRecordHeader), titleStyle: titleStyle) {
            if stats.record.total == .zero {
                Text(.deckDetailNoMatchesLabel)
                    .foregroundStyle(.secondary)
                Button(.logMatchTitle, systemImage: Constants.logMatchSymbol, action: onLogMatch)
            } else {
                NavigationLink(value: Route.deckStats(deckID: deck.uuid)) {
                    summary(stats)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func summary(_ stats: DeckStats) -> some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            HStack(alignment: .firstTextBaseline) {
                Text(stats.record.recordText)
                    .font(.title.bold())
                    .monospacedDigit()
                if let winRate = stats.record.winRate {
                    Text(.deckDetailWinRateLabel(winRate.formatted(.wholePercent)))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(.deckDetailStatsButton)
                    .foregroundStyle(.tint)
                Image(systemName: Constants.chevronSymbol)
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
            }
            HStack(spacing: Constants.badgeSpacing) {
                Text(.commonMatchCountLabel(stats.record.total))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                ForEach(Array(stats.recentResults.enumerated()), id: \.offset) { _, result in
                    MatchResultBadge(result: result)
                        .frame(width: badgeSide, height: badgeSide)
                }
            }
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
