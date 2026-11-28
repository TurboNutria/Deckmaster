import Testing
@testable import Deckmaster

struct NameNormalizerTests {
    /// Pairs seen in real Limitless lists (left) against TCGdex names (right).
    @Test(arguments: [
        ("Psychic Energy", "Basic Psychic Energy"),
        ("Dedenne-GX", "Dedenne GX"),
        ("Arceus & Dialga & Palkia-GX", "Arceus & Dialga & Palkia GX"),
        ("Ditto Prism Star", "Ditto ◇"),
        ("Boss's Orders", "Boss’s Orders"),
        ("Pokemon Catcher", "Pokémon Catcher"),
        ("Flabebe", "Flabébé"),
        ("Charizard-EX", "Charizard EX"),
        ("Iono", "  Iono "),
        ("Basic {P} Energy", "Psychic Energy"),
        ("{D} Energy", "Darkness Energy"),
        ("Unit Energy GRW", "Unit Energy GrassFireWater"),
        ("Unit Energy FDY", "Unit Energy FightingDarknessFairy"),
    ])
    func spellingsOfTheSameCardMatch(limitless: String, tcgdex: String) {
        #expect(NameNormalizer.normalize(limitless) == NameNormalizer.normalize(tcgdex))
    }

    @Test(arguments: [
        ("Charizard-EX", "Charizard ex"),
        ("Nidoran ♀", "Nidoran ♂"),
        ("Porygon-Z", "Porygon Z"),
        ("Double Turbo Energy", "Turbo Energy"),
        ("Unit Energy GRW", "Unit Energy LPM"),
    ])
    func differentCardsStayApart(first: String, second: String) {
        #expect(NameNormalizer.normalize(first) != NameNormalizer.normalize(second))
    }

    @Test func hyphenatedNamesKeepTheirHyphen() {
        #expect(NameNormalizer.normalize("Ho-Oh ex") == "ho-oh ex")
    }

    @Test func onlyBasicEnergyLosesThePrefix() {
        #expect(NameNormalizer.normalize("Basic Fire Energy") == "fire energy")
        #expect(NameNormalizer.normalize("Basic Energy Retrieval") == "basic energy retrieval")
    }

    @Test func unitEnergyKeepsTheSpellingAlreadyStored() {
        #expect(NameNormalizer.normalize("Unit Energy GrassFireWater") == "unit energy grassfirewater")
    }
}
