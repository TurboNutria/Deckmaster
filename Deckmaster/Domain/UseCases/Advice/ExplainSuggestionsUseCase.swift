import OSLog

/// Asks the model to order and explain the deck's suggestions. Nil when it
/// can't: the page then shows the suggestions in their own order and words.
struct ExplainSuggestionsUseCase {
    private let advisor: any DeckAdvising

    init(advisor: any DeckAdvising) {
        self.advisor = advisor
    }

    func execute(_ suggestions: [DeckSuggestion], deckName: String) async -> SuggestionExplanations? {
        guard !suggestions.isEmpty, advisor.availability.isAvailable else { return nil }
        do {
            return try await advisor.explain(suggestions.map(\.fact), deckName: deckName)
        } catch {
            Logger.advice.error("Explaining suggestions failed: \(error)")
            return nil
        }
    }
}
