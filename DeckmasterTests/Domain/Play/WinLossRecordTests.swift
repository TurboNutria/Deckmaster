import Testing
@testable import Deckmaster

struct WinLossRecordTests {
    @Test func countsEachResult() {
        let record = WinLossRecord([.win, .loss, .win, .tie, .win])
        #expect(record == WinLossRecord(wins: 3, losses: 1, ties: 1))
        #expect(record.total == 5)
    }

    @Test func winRateCountsTiesAsPlayedButNotWon() {
        #expect(WinLossRecord(wins: 7, losses: 3).winRate == 0.7)
        #expect(WinLossRecord(wins: 1, losses: 0, ties: 1).winRate == 0.5)
    }

    @Test func nothingPlayedHasNoWinRate() {
        #expect(WinLossRecord().winRate == nil)
    }

    @Test func recordsAdd() {
        #expect(WinLossRecord(wins: 2) + WinLossRecord(losses: 1, ties: 1) == WinLossRecord(wins: 2, losses: 1, ties: 1))
    }
}
