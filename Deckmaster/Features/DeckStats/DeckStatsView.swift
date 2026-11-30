import SwiftData
import SwiftUI

/// A deck's stats from its matches: win rate and its trend, going first or
/// second, matchups and tournaments. Filters by version and casual matches.
struct DeckStatsView: View {
    private enum Constants {
        static let emptySymbol = "chart.xyaxis.line"
        static let summarySpacing: CGFloat = 4
        static let minimumTrendPoints = 2
    }

    @Query private var decks: [Deck]
    @Query private var tournaments: [Tournament]
    @State private var filter = DeckStatsFilter()

    init(deckID: UUID) {
        var deck = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })
        deck.fetchLimit = 1
        _decks = Query(deck)
        _tournaments = Query(filter: #Predicate<Tournament> { $0.deckID == deckID }, sort: \Tournament.date, order: .reverse)
    }

    var body: some View {
        let deck = decks.first
        let summaries = deck?.matches.map(\.summary) ?? []
        let stats = DeckStatsCalculator.stats(for: summaries, filter: filter)
        GlassPage {
            if !summaries.isEmpty {
                filterSection(versions: deck?.versions?.map(\.number).sorted(by: >) ?? [])
            }
            if stats.record.total > .zero {
                summarySection(stats)
                if stats.goingFirst.total + stats.goingSecond.total > .zero {
                    turnsSection(stats)
                }
                GlassSection(title: Text(.deckStatsMatchupsHeader), titleStyle: .secondary) {
                    ForEach(stats.matchups) { matchup in
                        MatchupRow(matchup: matchup)
                    }
                } footer: {
                    Text(.deckStatsMatchupsFooter)
                }
            }
            if !tournaments.isEmpty {
                GlassSection(title: Text(.deckStatsTournamentsHeader), titleStyle: .secondary) {
                    ForEach(tournaments) { tournament in
                        GlassNavigationRow(value: .tournament(id: tournament.uuid)) {
                            TournamentRow(tournament: tournament)
                        }
                    }
                }
            }
        }
        .labeledContentStyle(RowLabeledContentStyle())
        .overlay {
            if summaries.isEmpty {
                ContentUnavailableView {
                    Label(.deckStatsEmptyLabel, systemImage: Constants.emptySymbol)
                } description: {
                    Text(.deckStatsEmptyDescription)
                }
            } else if stats.record.total == .zero {
                ContentUnavailableView(.deckStatsFilterEmptyLabel, systemImage: Constants.emptySymbol)
            }
        }
        .navigationTitle(.deckStatsTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func filterSection(versions: [Int]) -> some View {
        GlassSection {
            if versions.count > 1 {
                HStack {
                    Text(.logMatchVersionLabel)
                    Spacer()
                    Picker(.logMatchVersionLabel, selection: $filter.versionNumber) {
                        Text(.deckStatsAllVersionsOption).tag(Int?.none)
                        ForEach(versions, id: \.self) { number in
                            Text(.deckDetailVersionLabel(number)).tag(Optional(number))
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }
            }
            Toggle(.deckStatsCasualLabel, isOn: $filter.includesCasual)
        }
    }

    /// Only when some game noted who went first.
    private func turnsSection(_ stats: DeckStats) -> some View {
        GlassSection(title: Text(.deckStatsTurnsHeader), titleStyle: .secondary) {
            TurnRecordRow(title: .deckStatsGoingFirstLabel, record: stats.goingFirst)
            TurnRecordRow(title: .deckStatsGoingSecondLabel, record: stats.goingSecond)
        } footer: {
            Text(.deckStatsTurnsFooter)
        }
    }

    private func summarySection(_ stats: DeckStats) -> some View {
        GlassSection {
            VStack(alignment: .leading, spacing: Constants.summarySpacing) {
                if let winRate = stats.record.winRate {
                    Text(winRate, format: .wholePercent)
                        .font(.largeTitle.bold())
                        .monospacedDigit()
                }
                Text([stats.record.recordText, String(localized: .commonMatchCountLabel(stats.record.total))].joined(separator: TextSeparator.middleDot))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .accessibilityElement(children: .combine)
            if stats.trend.count >= Constants.minimumTrendPoints {
                WinRateChart(trend: stats.trend)
            }
        }
    }
}
