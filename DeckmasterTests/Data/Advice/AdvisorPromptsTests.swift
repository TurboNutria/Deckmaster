import Foundation
import Testing
@testable import Deckmaster

struct AdvisorPromptsTests {
    @Test func theInstructionsNameTheLanguage() {
        #expect(AdvisorPrompts.instructions(language: "Spanish").contains("Write in Spanish."))
    }

    @Test func suggestionsAreListedWithTheirIds() {
        let fix = DeckFix(
            line: DeckListEntry(count: 2, name: "Rare Candy", reference: nil, section: .trainer),
            cuts: [DeckFix.Cut(name: "Tech Card", count: 2)]
        )
        let staple = DeckSuggestion.staple(name: "Rare Candy", listsPlaying: 9, listCount: 10, typicalCount: 4, deckCount: 2, fix: fix)

        let prompt = AdvisorPrompts.explain([staple.fact], deckName: "Dragapult")

        #expect(prompt.contains("Deck: Dragapult."))
        #expect(prompt.contains(
            "- id: staple-rare candy | 9 of 10 recent tournament lists of this archetype play 4 Rare Candy; this deck plays 2. Fix: add 2, cutting 2 Tech Card."
        ))
    }

    @Test func adviceStatesTheNumbersSoTheModelDoesNotWorkThemOut() {
        let facts = MatchupAdviceFacts(
            deckName: "Dragapult",
            archetypeName: "Dragapult",
            record: WinLossRecord(wins: 7, losses: 6),
            hardest: [MatchupAdviceFacts.Matchup(name: "Gardevoir", record: WinLossRecord(wins: 1, losses: 5))],
            best: MatchupAdviceFacts.Matchup(name: "Charizard", record: WinLossRecord(wins: 6, losses: 1)),
            goingFirst: WinLossRecord(wins: 4, losses: 1),
            goingSecond: WinLossRecord(wins: 2, losses: 4),
            recent: WinLossRecord(wins: 3, losses: 2),
            techCandidates: [MatchupAdviceFacts.TechCandidate(name: "Iron Hands ex", listsPlaying: 4, listCount: 10)]
        )

        let prompt = AdvisorPrompts.advise(facts)

        #expect(prompt.contains("Record: 7–6–0 over 13 matches (54% wins)."))
        #expect(prompt.contains("Hardest matchups: Gardevoir 1–5–0 (17% wins)."))
        #expect(prompt.contains("Best matchup: Charizard 6–1–0 (86% wins)."))
        #expect(prompt.contains("When the deck went first, counted per game: 4–1–0 (80% wins). When it went second: 2–4–0 (33% wins)."))
        #expect(prompt.contains("Iron Hands ex (4 of 10 lists)"))
    }

    @Test func withoutCandidatesTheModelIsToldToLeaveTechsEmpty() {
        let facts = MatchupAdviceFacts(
            deckName: "Dragapult", archetypeName: nil, record: WinLossRecord(wins: 5), hardest: [], best: nil,
            goingFirst: WinLossRecord(), goingSecond: WinLossRecord(), recent: WinLossRecord(), techCandidates: []
        )
        let prompt = AdvisorPrompts.advise(facts)
        #expect(prompt.contains("There are no tech candidates: leave techs empty."))
        #expect(!prompt.contains("went first"))
    }
}
