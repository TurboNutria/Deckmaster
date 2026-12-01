import Testing
@testable import Deckmaster

struct CardHueTests {
    @Test func pokemonTakeTheirFirstType() {
        #expect(CardHue.resolve(category: .pokemon, types: ["Grass"], trainerType: nil) == .grass)
        #expect(CardHue.resolve(category: .pokemon, types: ["Water", "Darkness"], trainerType: nil) == .water)
    }

    @Test func basicEnergyTakesItsTypeAndSpecialEnergyIsColorless() {
        #expect(CardHue.resolve(category: .energy, types: ["Fighting"], trainerType: nil) == .fighting)
        #expect(CardHue.resolve(category: .energy, types: [], trainerType: nil) == .colorless)
    }

    @Test func trainersTakeTheirKind() {
        #expect(CardHue.resolve(category: .trainer, types: [], trainerType: "Item") == .item)
        #expect(CardHue.resolve(category: .trainer, types: [], trainerType: "Supporter") == .supporter)
        #expect(CardHue.resolve(category: .trainer, types: [], trainerType: "Stadium") == .stadium)
        #expect(CardHue.resolve(category: .trainer, types: [], trainerType: "Tool") == .tool)
    }

    @Test func unknownValuesAndMissingDetailsAreColorless() {
        #expect(CardHue.resolve(category: .trainer, types: [], trainerType: "Technical Machine") == .colorless)
        #expect(CardHue.resolve(category: .pokemon, types: ["Shadow"], trainerType: nil) == .colorless)
        #expect(CardHue.resolve(category: nil, types: [], trainerType: nil) == .colorless)
    }

    @Test func aGroupTakesItsMostCommonHue() {
        #expect(CardHue.dominant(among: [.fire, .water, .water]) == .water)
        #expect(CardHue.dominant(among: [.fire, .water]) == .fire, "Ties go to the first card")
    }

    @Test func anEnergySetListsEachTypeOnceInCardOrder() {
        let names = ["Grass Energy", "Fire Energy", "Basic Grass Energy", "Basic Metal Energy", "Fire Energy"]
        #expect(CardHue.basicEnergyTypes(inCardsNamed: names) == [.grass, .fire, .metal])
    }

    @Test func aSetWithAnythingButBasicEnergyHasNoEnergyTypes() {
        #expect(CardHue.basicEnergyTypes(inCardsNamed: ["Grass Energy", "Iono"]) == nil)
        #expect(CardHue.basicEnergyTypes(inCardsNamed: ["Grass Energy", "Double Turbo Energy"]) == nil)
        #expect(CardHue.basicEnergyTypes(inCardsNamed: []) == nil)
    }

    @Test func colorlessOnlyCountsWhenNothingElseDoes() {
        #expect(CardHue.dominant(among: [.colorless, .colorless, .grass]) == .grass)
        #expect(CardHue.dominant(among: [.colorless]) == .colorless)
        #expect(CardHue.dominant(among: []) == nil)
    }
}
