import Foundation

/// The text the model reads. Kept apart from the session so it can be tested.
nonisolated enum AdvisorPrompts {
    static func instructions(language: String) -> String {
        """
        You are a Pokémon TCG coach inside a deckbuilding app. You only order and explain \
        findings the app already made: never invent cards, numbers or rules. Be brief, \
        concrete and honest. Write in \(language). Keep card names in English.
        """
    }

    static func explain(_ facts: [SuggestionFact], deckName: String) -> String {
        let lines = facts.map { "- id: \($0.id) | \($0.text)" }.joined(separator: "\n")
        return """
        Deck: \(deckName).
        Order these suggestions from most to least important for how consistently the deck \
        plays, and explain each in one sentence of at most 20 words.

        \(lines)
        """
    }

    static func advise(_ facts: MatchupAdviceFacts) -> String {
        var lines = ["Deck: \(facts.deckName)" + (facts.archetypeName.map { " (archetype \($0))" } ?? "") + "."]
        lines.append("Record: \(record(facts.record)) over \(facts.record.total) matches\(winRate(facts.record)).")
        if facts.recent.total > .zero {
            lines.append("Last \(facts.recent.total) matches: \(record(facts.recent)).")
        }
        if facts.goingFirst.total + facts.goingSecond.total > .zero {
            lines.append(
                "When the deck went first, counted per game: \(record(facts.goingFirst))\(winRate(facts.goingFirst)). "
                    + "When it went second: \(record(facts.goingSecond))\(winRate(facts.goingSecond))."
            )
        }
        if !facts.hardest.isEmpty {
            lines.append("Hardest matchups: " + facts.hardest.map(matchup).joined(separator: "; ") + ".")
        }
        if let best = facts.best {
            lines.append("Best matchup: \(matchup(best)).")
        }
        if facts.techCandidates.isEmpty {
            lines.append("There are no tech candidates: leave techs empty.")
        } else {
            lines.append(
                "Tech candidates (cards some tournament lists of the archetype play and this deck doesn't): "
                    + facts.techCandidates.map { "\($0.name) (\($0.listsPlaying) of \($0.listCount) lists)" }.joined(separator: "; ") + "."
            )
        }
        lines.append("""

        Summarize how the deck is doing and what to work on. Then pick up to three tech \
        candidates that could help in the hardest matchups. Only use cards from the tech candidates.
        """)
        return lines.joined(separator: "\n")
    }

    /// "12–8–1".
    private static func record(_ record: WinLossRecord) -> String {
        "\(record.wins)–\(record.losses)–\(record.ties)"
    }

    /// "Gardevoir 2–5–0 (29% wins)".
    private static func matchup(_ matchup: MatchupAdviceFacts.Matchup) -> String {
        "\(matchup.name) \(record(matchup.record))\(winRate(matchup.record))"
    }

    /// " (29% wins)", or nothing before anything is played.
    private static func winRate(_ record: WinLossRecord) -> String {
        record.winRate.map { " (\(Int(($0 * 100).rounded()))% wins)" } ?? ""
    }
}
