import Foundation
import Testing
@testable import Deckmaster

struct DeckStatsCalculatorTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    private func match(
        _ day: Int,
        _ result: MatchResult,
        games: [GameRecord] = [],
        vs archetype: String? = nil,
        version: Int? = 1,
        kind: MatchKind = .casual
    ) -> MatchSummary {
        MatchSummary(
            date: start.addingTimeInterval(.days(Double(day))),
            result: result,
            games: games,
            opponentArchetypeID: archetype.map { "id-\($0)" },
            opponentArchetypeName: archetype,
            versionNumber: version,
            kind: kind
        )
    }

    @Test func noMatchesIsEmpty() {
        #expect(DeckStatsCalculator.stats(for: []) == .empty)
    }

    @Test func recordAndTrendFollowTheMatchesInDateOrder() {
        let stats = DeckStatsCalculator.stats(for: [match(2, .loss), match(1, .win), match(3, .win), match(4, .tie)])
        #expect(stats.record == WinLossRecord(wins: 2, losses: 1, ties: 1))
        #expect(stats.trend.map(\.winRate) == [1, 0.5, 2.0 / 3.0, 0.5])
        #expect(stats.lastPlayedAt == start.addingTimeInterval(.days(4)))
    }

    @Test func recentResultsAreTheLastFiveOldestFirst() {
        let results: [MatchResult] = [.loss, .loss, .win, .win, .loss, .win, .win]
        let stats = DeckStatsCalculator.stats(for: results.enumerated().map { match($0.offset, $0.element) })
        #expect(stats.recentResults == [.win, .win, .loss, .win, .win])
    }

    @Test func goingFirstAndSecondCountGamesAndSkipUnnotedOnes() {
        let stats = DeckStatsCalculator.stats(for: [
            match(1, .win, games: [GameRecord(.win, wentFirst: true), GameRecord(.loss, wentFirst: false), GameRecord(.win, wentFirst: true)]),
            match(2, .loss, games: [GameRecord(.loss, wentFirst: true), GameRecord(.loss)]),
        ])
        #expect(stats.goingFirst == WinLossRecord(wins: 2, losses: 1))
        #expect(stats.goingSecond == WinLossRecord(losses: 1))
    }

    @Test func casualMatchesCanBeLeftOut() {
        let matches = [match(1, .win), match(2, .loss, kind: .tournament), match(3, .loss, kind: .tournament)]
        #expect(DeckStatsCalculator.stats(for: matches).record == WinLossRecord(wins: 1, losses: 2))
        #expect(DeckStatsCalculator.stats(for: matches, filter: DeckStatsFilter(includesCasual: false)).record == WinLossRecord(losses: 2))
    }

    @Test func testingMatchesNeverCount() {
        let matches = [match(1, .win), match(2, .loss, kind: .testing), match(3, .loss, kind: .testing)]
        let stats = DeckStatsCalculator.stats(for: matches)
        #expect(stats.record == WinLossRecord(wins: 1))
        #expect(stats.trend.count == 1)
        #expect(stats.recentResults == [.win])
    }

    @Test func aVersionCountsOnlyItsOwnMatches() {
        let matches = [match(1, .win, version: 1), match(2, .loss, version: 2), match(3, .win, version: 2), match(4, .win, version: nil)]
        let stats = DeckStatsCalculator.stats(for: matches, filter: DeckStatsFilter(versionNumber: 2))
        #expect(stats.record == WinLossRecord(wins: 1, losses: 1))
        #expect(stats.trend.map(\.versionNumber) == [2, 2])
    }

    @Test func matchupsAreMostPlayedFirstWithUnnotedLast() {
        let stats = DeckStatsCalculator.stats(for: [
            match(1, .win, vs: "Raging Bolt ex"),
            match(2, .win, vs: "Dragapult ex"),
            match(3, .loss),
            match(4, .loss, vs: "Dragapult ex"),
            match(5, .win, vs: "Crustle"),
            match(6, .win, vs: "Dragapult ex"),
        ])
        #expect(stats.matchups.map(\.name) == ["Dragapult ex", "Crustle", "Raging Bolt ex", nil])
        #expect(stats.matchups[0].record == WinLossRecord(wins: 2, losses: 1))
        #expect(stats.matchups[3].archetypeID == nil)
    }

    @Test func aMatchupShowsItsWinRateFromFiveMatches() {
        let four = (1...4).map { match($0, .win, vs: "Crustle") }
        #expect(DeckStatsCalculator.stats(for: four).matchups[0].showsWinRate == false)
        #expect(DeckStatsCalculator.stats(for: four + [match(5, .loss, vs: "Crustle")]).matchups[0].showsWinRate)
    }

    @Test func aMatchupTakesTheNameOfItsLatestMatch() {
        let renamed = MatchSummary(
            date: start.addingTimeInterval(.days(9)),
            result: .win,
            opponentArchetypeID: "id-Crustle",
            opponentArchetypeName: "Crustle Box"
        )
        let stats = DeckStatsCalculator.stats(for: [match(1, .loss, vs: "Crustle"), renamed])
        #expect(stats.matchups.count == 1)
        #expect(stats.matchups[0].name == "Crustle Box")
    }
}
