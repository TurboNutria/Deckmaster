import Foundation
import Testing
@testable import Deckmaster

struct TCGdexDecodingTests {
    @Test func decodesAPokemonAndIgnoresPricing() throws {
        let card = try Fixture.decode("tcgdex-card-sv02-001", as: TCGdexCard.self)
        #expect(card.name == "Hoppip")
        #expect(card.category == "Pokemon")
        #expect(card.hp == 50)
        #expect(card.stage == "Basic")
        #expect(card.attacks?.first?.name == "Splashing Dodge")
        #expect(card.attacks?.first?.damage == "10")
        #expect(card.weaknesses?.first?.value == "×2")
        #expect(card.variants?.reverse == true)
    }

    @Test func decodesATrainer() throws {
        let card = try Fixture.decode("tcgdex-card-sv02-185", as: TCGdexCard.self)
        #expect(card.trainerType == "Supporter")
        #expect(card.effect?.isEmpty == false)
        #expect(card.attacks == nil)
    }

    @Test func damageMayBeText() throws {
        let json = Data(#"{"name": "Hyper Beam", "damage": "30+"}"#.utf8)
        let attack = try JSONDecoder().decode(TCGdexCard.Attack.self, from: json)
        #expect(attack.damage == "30+")
    }

    @Test func decodesASetWithItsPTCGLCode() throws {
        let set = try Fixture.decode("tcgdex-set-sv02", as: TCGdexSet.self)
        #expect(set.abbreviation?.official == "PAL")
        #expect(set.serie.id == "sv")
        #expect(set.cardCount.official == 193)
        #expect(set.cards.map(\.localId) == ["001", "002", "003", "185"])
    }

    @Test func parsesDayDates() throws {
        let date = try #require(TCGdexDate.parse("2023-06-09"))
        let parts = Calendar(identifier: .gregorian).dateComponents(in: .gmt, from: date)
        #expect([parts.year, parts.month, parts.day] == [2023, 6, 9])
    }
}
