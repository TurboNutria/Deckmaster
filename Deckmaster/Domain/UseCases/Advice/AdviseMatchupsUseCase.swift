/// Asks the model to read the deck's matchups. Only once the facts are
/// enough to say something, and only with the model available.
struct AdviseMatchupsUseCase {
    private let advisor: any DeckAdvising

    init(advisor: any DeckAdvising) {
        self.advisor = advisor
    }

    var availability: AdvisorAvailability {
        advisor.availability
    }

    func execute(_ facts: MatchupAdviceFacts) async throws -> MatchupAdvice {
        try await advisor.advise(facts)
    }
}
