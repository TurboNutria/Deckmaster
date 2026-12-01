import Testing
@testable import Deckmaster

struct MatchupAdviceTests {
    private let candidates = [
        MatchupAdviceFacts.TechCandidate(name: "Iron Hands ex", listsPlaying: 4, listCount: 10),
        MatchupAdviceFacts.TechCandidate(name: "Spikemuth Gym", listsPlaying: 3, listCount: 10),
    ]

    @Test func keepsOnlyCandidatesOnceWithAReason() {
        let advice = MatchupAdvice(
            summary: "  Work on Gardevoir.  ",
            techs: [
                ("IRON HANDS ex", "Takes extra prizes against Gardevoir."),
                ("Made Up Card", "Sounds great."),
                ("Iron Hands ex", "Again."),
                ("Spikemuth Gym", "   "),
            ],
            candidates: candidates
        )

        #expect(advice.summary == "Work on Gardevoir.")
        #expect(advice.techs.map(\.candidate.name) == ["Iron Hands ex"])
        #expect(advice.techs.first?.reason == "Takes extra prizes against Gardevoir.")
    }
}
