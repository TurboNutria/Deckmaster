import Foundation
import Observation

/// The Stats screen reads matches with `@Query`. This asks the model for
/// matchup advice, which is only shown for the facts it was asked about:
/// a new match or another filter makes it stale.
@Observable
final class DeckStatsViewModel {
    enum AdviceState: Equatable {
        case idle
        case loading
        case loaded(MatchupAdvice)
        case failed

        static func == (lhs: AdviceState, rhs: AdviceState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.loading, .loading), (.failed, .failed): true
            case let (.loaded(left), .loaded(right)): left == right
            default: false
            }
        }
    }

    private var adviceState = AdviceState.idle
    private var adviceFacts: MatchupAdviceFacts?
    private let adviseMatchups: AdviseMatchupsUseCase

    init(adviseMatchups: AdviseMatchupsUseCase) {
        self.adviseMatchups = adviseMatchups
    }

    convenience init(dependencies: AppDependencies) {
        self.init(adviseMatchups: AdviseMatchupsUseCase(advisor: dependencies.advisor))
    }

    var availability: AdvisorAvailability {
        adviseMatchups.availability
    }

    func adviceState(for facts: MatchupAdviceFacts) -> AdviceState {
        facts == adviceFacts ? adviceState : .idle
    }

    func advise(_ facts: MatchupAdviceFacts) async {
        guard facts.isEnough, availability.isAvailable, adviceState(for: facts) != .loading else { return }
        adviceFacts = facts
        adviceState = .loading
        do {
            let advice = try await adviseMatchups.execute(facts)
            guard facts == adviceFacts else { return }
            adviceState = .loaded(advice)
        } catch {
            guard facts == adviceFacts else { return }
            adviceState = .failed
        }
    }
}
