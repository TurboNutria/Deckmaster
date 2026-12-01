import Foundation
import Testing
@testable import Deckmaster

struct TestingStatsCalculatorTests {
    private let day = Date(timeIntervalSinceReferenceDate: 0)

    private func match(_ result: MatchResult, version: Int?) -> MatchSummary {
        MatchSummary(date: day, result: result, versionNumber: version, kind: .testing)
    }

    @Test func versionsAreGroupedOldestFirstWithADeletedDeckLast() {
        let matches = [match(.win, version: 2), match(.loss, version: nil), match(.loss, version: 1), match(.win, version: 2)]
        let versions = TestingStatsCalculator.versions(in: matches)
        #expect(versions.map(\.versionNumber) == [1, 2, nil])
        #expect(versions.map(\.record) == [WinLossRecord(losses: 1), WinLossRecord(wins: 2), WinLossRecord(losses: 1)])
    }

    @Test func aSessionComparesItsVersions() {
        let one = [MatchResult.loss, .loss, .loss, .loss, .win].map { match($0, version: 1) }
        let two = [MatchResult.win, .win, .win, .win, .win, .loss, .loss, .loss].map { match($0, version: 2) }
        let versions = TestingStatsCalculator.versions(in: one + two)
        #expect(versions.map(\.record) == [WinLossRecord(wins: 1, losses: 4), WinLossRecord(wins: 5, losses: 3)])
        #expect(versions.allSatisfy { $0.showsWinRate })
    }

    @Test func aWinRateNeedsFiveMatches() {
        let versions = TestingStatsCalculator.versions(in: [match(.win, version: 1)])
        #expect(versions.first?.showsWinRate == false)
        #expect(TestingStatsCalculator.versions(in: []).isEmpty)
    }

    @Test func aNewMatchStaysOnAnOlderVersionUntilANewerListIsMade() {
        let current = VersionStamp(number: 3, date: day)
        let olderLogged = VersionStamp(number: 2, date: day.addingTimeInterval(60))
        #expect(TestingStatsCalculator.defaultVersion(TestingSessionDefaults(deckID: nil, lastLogged: olderLogged, current: current)) == 2)

        let madeAfter = VersionStamp(number: 3, date: day.addingTimeInterval(120))
        #expect(TestingStatsCalculator.defaultVersion(TestingSessionDefaults(deckID: nil, lastLogged: olderLogged, current: madeAfter)) == nil)
    }

    @Test func theCurrentVersionIsNil() {
        let current = VersionStamp(number: 3, date: day)
        let onCurrent = VersionStamp(number: 3, date: day.addingTimeInterval(60))
        #expect(TestingStatsCalculator.defaultVersion(TestingSessionDefaults(deckID: nil, lastLogged: onCurrent, current: current)) == nil)
        #expect(TestingStatsCalculator.defaultVersion(TestingSessionDefaults(deckID: nil, lastLogged: nil, current: current)) == nil)
    }
}
