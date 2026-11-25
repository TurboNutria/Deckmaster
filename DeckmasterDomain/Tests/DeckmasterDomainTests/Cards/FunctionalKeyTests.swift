import Foundation
import Testing
@testable import DeckmasterDomain

struct FunctionalKeyTests {
    @Test func reprintsOfAPokemonShareTheKey() {
        let original = FunctionalKey.pokemon(name: "Flabébé", abilities: [], attacks: ["Fairy Wind"])
        let reprint = FunctionalKey.pokemon(name: "Flabebe", abilities: [], attacks: ["Fairy Wind"])
        #expect(original == reprint)

        let wimpod = FunctionalKey.pokemon(name: "Wimpod", abilities: ["Wimp Out"], attacks: ["Gnaw"])
        let wimpodReprint = FunctionalKey.pokemon(name: "Wimpod", abilities: ["Wimp Out"], attacks: ["gnaw"])
        #expect(wimpod == wimpodReprint)
    }

    @Test func samePokemonNameWithDifferentAttacksDiffers() {
        let first = FunctionalKey.pokemon(name: "Pikachu", abilities: [], attacks: ["Thunder Shock"])
        let second = FunctionalKey.pokemon(name: "Pikachu", abilities: [], attacks: ["Quick Attack", "Thunder"])
        #expect(first != second)
    }

    @Test func abilityAndAttackWithTheSameNameDiffer() {
        let ability = FunctionalKey.pokemon(name: "Mew", abilities: ["Versatile"], attacks: [])
        let attack = FunctionalKey.pokemon(name: "Mew", abilities: [], attacks: ["Versatile"])
        #expect(ability != attack)
    }

    @Test func trainersAndEnergyMatchByName() {
        #expect(FunctionalKey.trainer(name: "Boss’s Orders") == .trainer(name: "Boss's Orders"))
        #expect(FunctionalKey.energy(name: "Basic Psychic Energy") == .energy(name: "Psychic Energy"))
    }

    @Test func categoryIsPartOfTheKey() {
        #expect(FunctionalKey.trainer(name: "Lightning Energy") != .energy(name: "Lightning Energy"))
    }

    @Test func rawFormatIsStable() {
        #expect(FunctionalKey.trainer(name: "Iono").rawValue == "trainer:iono")
        #expect(FunctionalKey.energy(name: "Basic Fire Energy").rawValue == "energy:fire energy")
        #expect(FunctionalKey.pokemon(name: "Wimpod", abilities: ["Wimp Out"], attacks: ["Gnaw", "Bite"]).rawValue
            == "pokemon:wimpod|wimp out|gnaw;bite")
    }

    @Test func encodesAsAPlainString() throws {
        let data = try JSONEncoder().encode(FunctionalKey.trainer(name: "Iono"))
        #expect(String(decoding: data, as: UTF8.self) == "\"trainer:iono\"")
    }
}
