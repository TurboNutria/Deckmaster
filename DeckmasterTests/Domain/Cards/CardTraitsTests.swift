import Testing
@testable import Deckmaster

struct CardTraitsTests {
    @Test func scarletAndVioletACESpecsComeFromTheRarity() {
        let traits = CardTraits.of(cardID: "sv05-157", name: "Prime Catcher", category: .trainer, rarity: "ACE SPEC Rare")
        #expect(traits == .aceSpec)
    }

    @Test func blackAndWhiteACESpecsComeFromTheirIDs() {
        #expect(CardTraits.of(cardID: "bw7-137", name: "Computer Search", category: .trainer, rarity: "Rare").contains(.aceSpec))
        #expect(!CardTraits.of(cardID: "base1-71", name: "Computer Search", category: .trainer, rarity: "Rare").contains(.aceSpec))
    }

    @Test func radiantAndPrismStarComeFromTheName() {
        #expect(CardTraits.of(cardID: "swsh10-046", name: "Radiant Greninja", category: .pokemon, stage: "Basic") == [.radiant, .basicPokemon])
        #expect(CardTraits.of(cardID: "sm8-154", name: "Ditto ◇", category: .pokemon, stage: "Basic").contains(.prismStar))
        #expect(CardTraits.of(cardID: "x", name: "Ditto Prism Star", category: nil).contains(.prismStar))
    }

    @Test func basicEnergyComesFromTheEnergyType() {
        #expect(CardTraits.of(cardID: "sve-1", name: "Grass Energy", category: .energy, energyType: "Normal") == .basicEnergy)
        #expect(CardTraits.of(cardID: "twm-167", name: "Legacy Energy", category: .energy, energyType: "Special").isEmpty)
    }

    @Test(arguments: ["Psychic Energy", "Basic {P} Energy", "Basic Darkness Energy"])
    func basicEnergyIsKnownByNameBeforeDetails(name: String) {
        #expect(CardTraits.of(cardID: "x", name: name, category: nil) == .basicEnergy)
    }

    @Test func specialEnergyIsNotBasicByName() {
        #expect(CardTraits.of(cardID: "x", name: "Double Turbo Energy", category: nil).isEmpty)
    }

    @Test func onlyBasicStagePokemonAreBasic() {
        #expect(CardTraits.of(cardID: "x", name: "Drakloak", category: .pokemon, stage: "Stage1").isEmpty)
        #expect(CardTraits.of(cardID: "x", name: "Dreepy", category: .pokemon, stage: "Basic") == .basicPokemon)
    }
}
