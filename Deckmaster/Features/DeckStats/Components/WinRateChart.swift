import Charts
import SwiftUI

/// The win rate after each match, with 50% marked and a line where each
/// version starts.
struct WinRateChart: View {
    private enum Constants {
        static let height: CGFloat = 160
        static let half = 0.5
        static let dash: [CGFloat] = [3, 4]
        static let pointSize: CGFloat = 40
        static let versionLineOpacity = 0.5
    }

    let trend: [DeckStats.TrendPoint]

    @ScaledMetric(relativeTo: .body) private var height = Constants.height

    var body: some View {
        Chart {
            RuleMark(y: .value(Text(.deckStatsWinRateLabel), Constants.half))
                .lineStyle(StrokeStyle(dash: Constants.dash))
                .foregroundStyle(.secondary)
            ForEach(versionStarts, id: \.index) { start in
                RuleMark(x: .value(Text(.deckStatsMatchAxisLabel), start.index))
                    .foregroundStyle(.secondary.opacity(Constants.versionLineOpacity))
                    .annotation(position: .top, alignment: .leading) {
                        Text(.deckDetailVersionLabel(start.number))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
            }
            ForEach(Array(trend.enumerated()), id: \.offset) { index, point in
                LineMark(
                    x: .value(Text(.deckStatsMatchAxisLabel), index + 1),
                    y: .value(Text(.deckStatsWinRateLabel), point.winRate)
                )
                .interpolationMethod(.monotone)
            }
            if let last = trend.last {
                PointMark(
                    x: .value(Text(.deckStatsMatchAxisLabel), trend.count),
                    y: .value(Text(.deckStatsWinRateLabel), last.winRate)
                )
                .symbolSize(Constants.pointSize)
            }
        }
        .chartYScale(domain: 0...1)
        .chartXScale(domain: 1...max(trend.count, 2))
        .chartYAxis {
            AxisMarks(values: [0, Constants.half, 1]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let rate = value.as(Double.self) { Text(rate, format: .wholePercent) }
                }
            }
        }
        .chartXAxis(.hidden)
        .frame(height: height)
        .accessibilityLabel(Text(.deckStatsTrendLabel))
    }

    /// Where the version changes from the match before, as 1-based match numbers.
    private var versionStarts: [(index: Int, number: Int)] {
        trend.enumerated().compactMap { index, point in
            guard index > 0, let number = point.versionNumber, number != trend[index - 1].versionNumber else { return nil }
            return (index + 1, number)
        }
    }
}
