import Foundation
import Testing
@testable import Deckmaster

struct BanListTests {
    @Test func trainersAreBannedByNameInAnyPrinting() {
        #expect(BanList.isBanned(name: "Hex Maniac", category: .trainer, setID: "xy7", number: "75a", in: .expanded))
        #expect(BanList.isBanned(name: "Red Card", category: .trainer, setID: "g1", number: "71", in: .expanded))
        #expect(BanList.isBanned(name: "Lt. Surge’s Strategy", category: nil, setID: "sm115", number: "60", in: .expanded), "Curly apostrophe, no details yet")
        #expect(!BanList.isBanned(name: "Hex Maniac", category: .trainer, setID: "xy7", number: "75", in: .standard))
    }

    @Test func pokemonAreBannedOnlyInTheListedPrintings() {
        #expect(BanList.isBanned(name: "Sableye", category: .pokemon, setID: "bw5", number: "62", in: .expanded))
        #expect(!BanList.isBanned(name: "Sableye", category: .pokemon, setID: "xy7", number: "44", in: .expanded), "Another Sableye card")
        #expect(BanList.isBanned(name: "Shaymin EX", category: .pokemon, setID: "xy6", number: "77a", in: .expanded))
        #expect(!BanList.isBanned(name: "Shaymin EX", category: .pokemon, setID: "xyp", number: "XY148", in: .expanded))
        #expect(BanList.isBanned(name: "Flapple", category: .pokemon, setID: "swsh4.5sv", number: "SV013", in: .expanded), "Zero-padded numbers match")
        #expect(BanList.isBanned(name: "Medicham V", category: .pokemon, setID: "swsh7", number: "083", in: .expanded))
    }

    @Test func aBannedCardIsNotLegalInExpandedWhateverTCGdexSays() {
        let sableye = CatalogCard(cardID: "bw5-62", setID: "bw5", localID: "62", name: "Sableye", sortIndex: 0)
        sableye.categoryRaw = CardCategory.pokemon.rawValue
        sableye.isExpandedLegal = true

        let entry = sableye.deckEntry(count: 1, setReleaseDate: nil, now: .now)

        #expect(entry.expandedLegality == .notLegal)
        #expect(sableye.isBanned(in: .expanded))
        #expect(DeckValidator.validate([entry], format: .expanded).notLegalCardIDs == ["bw5-62"])
    }
}
