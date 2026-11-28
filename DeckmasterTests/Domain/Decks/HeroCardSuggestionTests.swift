import Testing
@testable import Deckmaster

struct HeroCardSuggestionTests {
    @Test func aRuleBoxPokemonBeatsMoreCopiesOfABasic() {
        let deck: [DeckEntry] = [.pokemon("Dreepy", 4), .pokemon("Drakloak", 4, basic: false), .pokemon("Dragapult ex", 2, id: "sv06-130", basic: false)]
        #expect(HeroCardSuggestion.pick(from: deck) == "sv06-130")
    }

    @Test(arguments: ["Lugia VSTAR", "Charizard ex", "Zoroark-GX", "Mewtwo-EX", "Arceus V", "Eternatus VMAX"])
    func everyRuleBoxCounts(name: String) {
        let deck: [DeckEntry] = [.pokemon("Pidgey", 4), .pokemon(name, 1, id: "hero")]
        #expect(HeroCardSuggestion.pick(from: deck) == "hero")
    }

    @Test func withoutRuleBoxesTheMostCopiesWinThenListOrder() {
        #expect(HeroCardSuggestion.pick(from: [.pokemon("Pidgey", 2), .pokemon("Tynamo", 4, id: "a"), .pokemon("Electrike", 4, id: "b")]) == "a")
    }

    @Test func trainersAndEnergyAreNeverTheHero() {
        #expect(HeroCardSuggestion.pick(from: [.trainer("Iono", 4), .basicEnergy("Psychic Energy", 8)]) == nil)
    }
}
