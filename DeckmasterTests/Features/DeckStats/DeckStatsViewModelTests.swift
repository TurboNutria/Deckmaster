import Foundation
import Testing
@testable import Deckmaster

struct DeckStatsViewModelTests {
    private let advisor = FakeDeckAdvisor()
    private let viewModel: DeckStatsViewModel
    private let candidate = MatchupAdviceFacts.TechCandidate(name: "Iron Hands ex", listsPlaying: 4, listCount: 10)

    init() {
        viewModel = DeckStatsViewModel(adviseMatchups: AdviseMatchupsUseCase(advisor: advisor))
    }

    @Test func adviceBelongsToTheFactsItWasAskedAbout() async {
        advisor.advice.value = ("Work on Gardevoir.", [("Iron Hands ex", "Big hits.")])
        let facts = facts(losses: 5)

        await viewModel.advise(facts)

        guard case .loaded(let advice) = viewModel.adviceState(for: facts) else {
            Issue.record("Expected advice")
            return
        }
        #expect(advice.summary == "Work on Gardevoir.")
        #expect(advice.techs.map(\.candidate) == [candidate])
        #expect(viewModel.adviceState(for: self.facts(losses: 6)) == .idle, "A new match makes it stale")
    }

    @Test func notEnoughFactsOrNoModelAsksNothing() async {
        await viewModel.advise(MatchupAdviceFacts(
            deckName: "Dragapult", archetypeName: nil, record: WinLossRecord(), hardest: [], best: nil,
            goingFirst: WinLossRecord(), goingSecond: WinLossRecord(), recent: WinLossRecord(), techCandidates: []
        ))
        advisor.availabilityBox.value = .deviceNotEligible
        await viewModel.advise(facts(losses: 5))

        #expect(advisor.adviseRequests.value.isEmpty)
    }

    @Test func aFailureCanBeRetried() async {
        advisor.error.value = URLError(.cancelled)
        let facts = facts(losses: 5)

        await viewModel.advise(facts)
        #expect(viewModel.adviceState(for: facts) == .failed)

        advisor.error.value = nil
        await viewModel.advise(facts)
        #expect(advisor.adviseRequests.value.count == 2)
    }

    private func facts(losses: Int) -> MatchupAdviceFacts {
        MatchupAdviceFacts(
            deckName: "Dragapult",
            archetypeName: "Dragapult",
            record: WinLossRecord(wins: 1, losses: losses),
            hardest: [MatchupAdviceFacts.Matchup(name: "Gardevoir", record: WinLossRecord(wins: 1, losses: losses))],
            best: nil,
            goingFirst: WinLossRecord(),
            goingSecond: WinLossRecord(),
            recent: WinLossRecord(),
            techCandidates: [candidate]
        )
    }
}
