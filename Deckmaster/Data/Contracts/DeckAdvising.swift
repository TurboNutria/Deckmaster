/// A language model that orders and explains what the app's own code found.
/// It never decides what to suggest.
nonisolated protocol DeckAdvising: Sendable {
    var availability: AdvisorAvailability { get }
    func explain(_ facts: [SuggestionFact], deckName: String) async throws -> SuggestionExplanations
    func advise(_ facts: MatchupAdviceFacts) async throws -> MatchupAdvice
}
