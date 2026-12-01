import Foundation

/// What the model made of the deck's suggestions: an order and a sentence
/// for each. Nothing in it is trusted as it comes; `ordering(_:)` drops ids
/// it doesn't know and keeps the ones it forgot.
nonisolated struct SuggestionExplanations: Hashable, Sendable {
    /// Suggestion ids, most important first.
    let order: [String]
    /// By suggestion id.
    let sentences: [String: String]

    init(order: [String], sentences: [String: String]) {
        self.order = order
        self.sentences = sentences
    }

    /// The suggestions in the model's order. Any it left out follow in
    /// their own order, so nothing our code found is ever lost.
    func ordering(_ suggestions: [DeckSuggestion]) -> [DeckSuggestion] {
        let byID = Dictionary(suggestions.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var seen: Set<String> = []
        let ranked = order.compactMap { id -> DeckSuggestion? in
            guard seen.insert(id).inserted else { return nil }
            return byID[id]
        }
        return ranked + suggestions.filter { !seen.contains($0.id) }
    }

    /// Only for a suggestion it was given, and never empty.
    func sentence(for suggestion: DeckSuggestion) -> String? {
        guard let sentence = sentences[suggestion.id]?.trimmingCharacters(in: .whitespacesAndNewlines), !sentence.isEmpty else {
            return nil
        }
        return sentence
    }
}
