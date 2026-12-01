/// One suggestion as the model reads it: its id and a plain line of facts.
nonisolated struct SuggestionFact: Hashable, Sendable {
    let id: String
    let text: String
}
