import Testing
@testable import Deckmaster

struct MatchResultRuleTests {
    @Test func noGamesLeavesTheResultToTheTrainer() {
        #expect(MatchResultRule.result(from: []) == nil)
    }

    @Test(arguments: [
        ([MatchResult.win, .loss, .win], MatchResult.win),
        ([.win, .win], .win),
        ([.loss, .win, .loss], .loss),
        ([.win, .loss], .tie),
        ([.tie], .tie),
        ([.win, .tie], .win),
    ])
    func moreGamesWonOrLostDecides(games: [MatchResult], expected: MatchResult) {
        #expect(MatchResultRule.result(from: games.map { GameRecord($0) }) == expected)
    }
}
