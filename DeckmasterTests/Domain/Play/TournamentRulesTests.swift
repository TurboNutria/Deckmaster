import Foundation
import Testing
@testable import Deckmaster

struct TournamentRulesTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Madrid")!
        return calendar
    }()

    private func date(_ day: Int, hour: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour))!
    }

    @Test func theFirstRoundIsOne() {
        #expect(TournamentRules.nextRound(after: []) == 1)
        #expect(TournamentRules.nextRound(after: [nil]) == 1)
    }

    @Test func nextRoundFollowsTheHighestNotTheCount() {
        #expect(TournamentRules.nextRound(after: [1, 2]) == 3)
        #expect(TournamentRules.nextRound(after: [3, 1]) == 4)
        #expect(TournamentRules.nextRound(after: [1, nil, 2]) == 3)
    }

    @Test func todayStartsInProgress() {
        #expect(!TournamentRules.startsFinished(on: date(28, hour: 9), now: date(28, hour: 20), calendar: calendar))
    }

    @Test func laterTodayAndTomorrowStartInProgress() {
        #expect(!TournamentRules.startsFinished(on: date(28, hour: 22), now: date(28, hour: 8), calendar: calendar))
        #expect(!TournamentRules.startsFinished(on: date(29, hour: 10), now: date(28, hour: 8), calendar: calendar))
    }

    @Test func anEarlierDayStartsFinished() {
        #expect(TournamentRules.startsFinished(on: date(27, hour: 23), now: date(28, hour: 0), calendar: calendar))
    }

    @Test func zeroOrLessIsNoNumber() {
        #expect(TournamentRules.positive(nil) == nil)
        #expect(TournamentRules.positive(0) == nil)
        #expect(TournamentRules.positive(-2) == nil)
        #expect(TournamentRules.positive(11) == 11)
    }

    @Test func aPlacingCantBeWorseThanLast() {
        #expect(TournamentRules.isPlacingPossible(2, playerCount: 32))
        #expect(TournamentRules.isPlacingPossible(32, playerCount: 32))
        #expect(!TournamentRules.isPlacingPossible(33, playerCount: 32))
        #expect(TournamentRules.isPlacingPossible(5, playerCount: nil))
        #expect(TournamentRules.isPlacingPossible(nil, playerCount: 8))
        #expect(TournamentRules.isPlacingPossible(5, playerCount: 0), "Zero players means none was given")
    }

    @Test func onlineHasNoVenue() {
        #expect(TournamentCategory.allCases.filter { !$0.hasVenue } == [.online])
    }
}
